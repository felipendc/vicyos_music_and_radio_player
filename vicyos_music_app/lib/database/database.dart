import 'dart:convert';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/flags/build_flags.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/models/folder_sources.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/fetch_radio_manifest_version.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/has_internet.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/turn_radio_on_based_on_user_country.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_australia.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_brazil.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_canada.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_united_kingdom.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_united_states.dart';
import 'package:vicyos_music/app/radio_player/widgets/show_radio_top_message.dart';
import 'package:vicyos_music/app/services/media_fetcher.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

import 'database_on_upgrade_logs.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('vicyos_music.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,

      // I increase the version here, whenever a modify or create a new table.
      version: 2,
      onCreate: _createDB,

      onUpgrade: (db, oldVersion, newVersion) async {
        // migrations will be added there

        // Version 2
        if (oldVersion < 2) {
          await setupRadioTablesAndInitialData(db);
        }

        // Version 3
        // if (oldVersion < 3) {
        //   await version3(db);
        // }
      },

      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<Map<String, dynamic>?> _getFolderByPath(
    Database db,
    String folderPath,
  ) async {
    final result = await db.query(
      'music_folders',
      where: 'folder_path = ?',
      whereArgs: [folderPath],
      limit: 1,
    );

    return result.isNotEmpty ? result.first : null;
  }

  String safeDecode(String input) {
    try {
      if (input.contains('%')) {
        // Only try to decode if it's really a percent-encoded URI
        return Uri.decodeFull(input);
      }
    } catch (_) {
      // If decode fails, keep the original
    }
    return input;
  }

  Future<void> autoRemoveMediaFromCurrentPlaylist(
    String singleMediaPath,
  ) async {
    // Normalize input path safely
    final String singleMediaPathNormalized = safeDecode(
      singleMediaPath,
    ).replaceAll('\\', '/').trim().toLowerCase();

    // Gets the player's current playlist
    final playlist = audioPlayer.audioSources;

    if (playlist.isEmpty) {
      return;
    }

    // Always remove invalid items (backwards)
    for (int i = playlist.length - 1; i >= 0; i--) {
      final src = playlist[i];

      if (src is UriAudioSource) {
        String path = src.uri.toString();

        // Safe normalization (no decode errors)
        String decodedPathNormalized = safeDecode(
          path,
        ).replaceAll('\\', '/').trim().toLowerCase();

        if (decodedPathNormalized.contains(singleMediaPathNormalized)) {
          await audioPlayer.removeAudioSourceAt(i);

          if (i == audioPlayer.currentIndex) {
            updateMediaNameAndFolderNameManually();
          }

          // Get the current playlist index
          playbackQueueLength = audioPlayer.audioSources.length;
          rebuildPlaybackQueueLengthNotifier();
        }
      }
    }

    if (audioPlayer.audioSources.isEmpty) {
      // Clear the player audioSources list and reset variables and te db player state
      await clearPlaylist();
    }
  }

  Future<List<String>> removeEmptyFoldersFromDB() async {
    final db = await database;

    final result = await db.query(
      'music_folders',
      columns: ['folder_path', 'folder_content'],
    );

    final emptyPaths = <String>[];

    for (final folder in result) {
      final content = folder['folder_content'] as String;
      final decoded = jsonDecode(content);

      if (decoded is List && decoded.isEmpty) {
        emptyPaths.add(folder['folder_path'] as String);
      }
    }

    // Now delete them
    for (final path in emptyPaths) {
      await db.delete(
        'music_folders',
        where: 'folder_path = ?',
        whereArgs: [path],
      );
    }

    return emptyPaths;
  }

  Future<void> cleanUpRemoveEmptyFoldersAndOldMedias() async {
    // ------------- REMOVE OLD MEDIA FROM DATABASE -----------
    final oldPaths = (await AppDatabase.instance.getAllMediaPathsFromDB(
      filter: MediaTypeFilter.audioAndVideo,
    )).map((media) => media.path).toSet();

    final newPaths = (await MediaFetcher.fetchMedia())
        .map((media) => media.path)
        .toSet();

    final removedPaths = oldPaths.difference(newPaths);

    if (removedPaths.isNotEmpty) {
      for (final path in removedPaths) {
        await deleteMediaPath(path);
      }
    }

    // ------- DELETE EMPTY FOLDERS FROM DATABASE --------

    // Excellent
    await AppDatabase.instance.removeEmptyFoldersFromDB();

    // NEW IMPROVED CODE WITH THE SAME LOGIC FROM OLD CODE DOWN BELLOW:
    // final db = await database;
    // final folders = await db.query(
    //   'music_folders',
    //   columns: ['folder_path', 'folder_content'],
    // );
    //
    // for (final folder in folders) {
    //   final decoded = jsonDecode(folder['folder_content'] as String);
    //
    //   if (decoded.isEmpty) {
    //     await AppDatabase.instance.removeFolderFromDB(
    //       folder['folder_path'] as String,
    //     );
    //   }
    // }

    // OLD COLD:
    // final allFolderFromDatabase =
    //     await AppDatabase.instance.getAllFolderPathsFromDB();
    //
    // for (String folderPath in allFolderFromDatabase) {
    //   final folderContent =
    //       await AppDatabase.instance.getFolderContentByPath(folderPath);
    //   if (folderContent.isEmpty) {
    //     await AppDatabase.instance.removeFolderFromDB(folderPath);
    //   }
    // }
  }

  // Saving and syncing folders one by one
  Future<void> syncFolder({
    required FolderSources folder,
    required bool isFromMediaWatcherListener,
  }) async {
    if (!isFromMediaWatcherListener) {
      rebuildHomePageFolderListNotifier(FetchingMedia.fetching);
    }

    final db = await database;

    // ===========================================================
    // 0) BLOCKLIST LOGIC - REMOVE FROM ALL TABLES
    // ===========================================================

    // Remove any blocked media before processing the folder
    // folder.mediaPathList = [
    //   for (final media in folder.mediaPathList)
    //     if (!await AppDatabase.instance.isBlockedPath(media.path)) media
    // ];

    // After cleaning the blocked media, recalculate counters
    int audioCount = 0;
    int videoCount = 0;

    for (final m in folder.mediaPathList) {
      if (m.mediaType == "audio") audioCount++;
      if (m.mediaType == "video") videoCount++;
    }

    folder.folderSongCount = audioCount;
    folder.folderVideoCount = videoCount;

    if (audioCount > 0 && videoCount == 0) {
      folder.mediaTypeFilter = MediaTypeFilter.audioOnly.toString();
    } else if (audioCount == 0 && videoCount > 0) {
      folder.mediaTypeFilter = MediaTypeFilter.videoOnly.toString();
    } else if (audioCount > 0 && videoCount > 0) {
      folder.mediaTypeFilter = MediaTypeFilter.audioAndVideo.toString();
    } else {
      folder.mediaTypeFilter = MediaTypeFilter.none.toString();
    }

    // Look up the folder in the database
    final existing = await _getFolderByPath(db, folder.folderPath);

    // ===============================
    // Case 1: New folder
    // ===============================
    if (existing == null) {
      final List<MediaInfo> enriched = [];

      for (final media in folder.mediaPathList) {
        enriched.add(media);
      }

      await db.insert('music_folders', {
        'folder_name': folder.folderName,
        'folder_path': folder.folderPath,
        'song_count': folder.folderSongCount,
        'video_count': folder.folderVideoCount,
        'folder_content': jsonEncode(enriched.map((e) => e.toMap()).toList()),
        'media_type_filter': folder.mediaTypeFilter,
      });

      return;
    }

    // ===============================
    // Case 2: Existing folder
    // ===============================

    // Old media stored in the database
    final List decoded = jsonDecode(existing['folder_content'] as String);

    final List<MediaInfo> oldMedia = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    final Set<String> newPaths = folder.mediaPathList
        .map((e) => e.path)
        .toSet();
    final Set<String> oldPaths = oldMedia.map((e) => e.path).toSet();

    // ===============================
    // Update database
    // ===============================
    await db.update(
      'music_folders',
      {
        'song_count': folder.folderSongCount,
        'video_count': folder.folderVideoCount,
        'folder_content': jsonEncode(
          folder.mediaPathList.map((e) => e.toMap()).toList(),
        ),
        'media_type_filter': folder.mediaTypeFilter,
      },
      where: 'folder_path = ?',
      whereArgs: [folder.folderPath],
    );

    // ===============================
    // Removed files
    // ===============================
    final removedPaths = oldPaths.difference(newPaths);

    if (removedPaths.isNotEmpty) {
      for (final path in removedPaths) {
        await deleteMediaPath(path);
      }
    }

    // Get the current playlist index
    playbackQueueLength = audioPlayer.audioSources.length;
    rebuildPlaybackQueueLengthNotifier();

    currentMediaNameNotifier();
  }

  // Remove a folder from the database
  Future<void> removeFolderFromDB(String folderPath) async {
    final db = await AppDatabase.instance.database;

    final List<MediaInfo> getFolderContent = await AppDatabase.instance
        .getFolderContentByPath(folderPath);

    // Delete all the media from this folder from playlist
    for (MediaInfo media in getFolderContent) {
      await AppDatabase.instance.deleteMediaPath(media.path);
    }

    // Only then, delete the folder
    await db.delete(
      'music_folders',
      where: 'LOWER(folder_path) = LOWER(?)',
      whereArgs: [folderPath],
    );
  }

  // Check if folder exists in the database
  Future<bool> folderExistsInDB(String folderPath) async {
    final db = await AppDatabase.instance.database;

    final result = await db.query(
      'music_folders', // Table
      columns: ['folder_path'], // Only get the column folder_path
      where: 'folder_path = ?', // Statement
      whereArgs: [folderPath], // folder_path value
      limit: 1, // We only need one result
    );

    // If result isn't empty, the folder exists
    return result.isNotEmpty;
  }

  // Return the music_folders model to access the music_folders[index].value
  Future<List<FolderSources>> getFolders() async {
    final db = await AppDatabase.instance.database;

    final result = await db.query('music_folders');

    return result.map((row) {
      return FolderSources(
        folderName: row['folder_name'] as String,
        folderPath: row['folder_path'] as String,
        folderSongCount: row['song_count'] as int,
        folderVideoCount: row['video_count'] as int,
        mediaPathList: const [],
        // It will be loaded later
        mediaTypeFilter: row['media_type_filter'] as String,
      );
    }).toList();
  }

  // Return a list of folder_path to the list.view
  Future<List<String>> getFolderPaths() async {
    final db = await AppDatabase.instance.database;

    final result = await db.query(
      'music_folders',
      columns: ['folder_path'],
      orderBy: 'folder_path ASC', // Optional
    );

    return result.map((row) => row['folder_path'] as String).toList();
  }

  Future<int> getMediaFromDBLength({required MediaTypeFilter filter}) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query('music_folders');

    int count = 0;

    final Set<String> acceptedTypes = switch (filter) {
      MediaTypeFilter.audioOnly => {'audio'},
      MediaTypeFilter.videoOnly => {'video'},
      _ => {'audio', 'video'},
    };

    for (final row in result) {
      final String jsonString = row['folder_content'] as String;

      final List mediaList = jsonDecode(jsonString);

      for (final media in mediaList) {
        final type = media['mediaType']; // directly form JSON

        if (acceptedTypes.contains(type)) {
          count++;
        }
      }
    }

    return count;
  }

  // Look for all the Music in the database
  Future<List<MediaInfo>> getAllMediaPathsFromDB({
    required MediaTypeFilter filter,
  }) async {
    final db = await AppDatabase.instance.database;
    final result = await db.query('music_folders');
    final List<MediaInfo> allMedia = [];

    // Defines which types to accept based on the filter
    List<String> acceptedTypes;
    switch (filter) {
      case MediaTypeFilter.audioOnly:
        acceptedTypes = ['audio'];
        break;
      case MediaTypeFilter.videoOnly:
        acceptedTypes = ['video'];
        break;
      case MediaTypeFilter.audioAndVideo:
      default:
        acceptedTypes = ['audio', 'video'];
        break;
    }

    for (final row in result) {
      final List mediaList = jsonDecode(row['folder_content'] as String);
      for (final media in mediaList) {
        final mediaInfo = MediaInfo.fromMap(media);
        if (acceptedTypes.contains(mediaInfo.mediaType)) {
          allMedia.add(mediaInfo);
        }
      }
    }

    allMedia.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );

    return allMedia;
  }

  // Look for all the folders in the database
  Future<List<String>> getAllFolderPathsFromDB() async {
    final db = await AppDatabase.instance.database;

    final result = await db.query('music_folders', columns: ['folder_path']);

    return result.map((e) => e['folder_path'] as String).toList();
  }

  // Remove deleted folders from the database
  Future<void> removeDeletedFoldersFromDB(List<String> deviceFolders) async {
    final db = await AppDatabase.instance.database;

    final dbFolders = await getAllFolderPathsFromDB();

    final deviceSet = deviceFolders.toSet();

    for (final dbPath in dbFolders) {
      if (!deviceSet.contains(dbPath)) {
        await db.delete(
          'music_folders',
          where: 'folder_path = ?',
          whereArgs: [dbPath],
        );
      }
    }
  }

  // Check if a media path exists in the Database
  Future<bool> pathExistsInAnyFolder(String inputPath) async {
    final db = await AppDatabase.instance.database;

    // Convert the input path to lowercase for case-insensitive comparison
    final cleaned = inputPath.toLowerCase();

    // Retrieve all rows from the music_folders table
    final result = await db.query('music_folders');

    for (final row in result) {
      // Decode the folder_content JSON (list of media objects)
      final List mediaList = jsonDecode(row['folder_content'] as String);

      for (final media in mediaList) {
        // Normalize each media's path for comparison
        final path = (media['path'] as String).toLowerCase();

        // Check for an exact case-insensitive match
        if (path == cleaned) {
          return true; // Path found inside this folder
        }
      }
    }

    return false; // Path not found in any folder
  }

  Future<bool> folderPathExistsInTheDB(String folderPath) async {
    final db = await AppDatabase.instance.database;

    // Normalize input for case-insensitive comparison
    final cleaned = folderPath.toLowerCase();

    // Query the database using LOWER() to ignore case differences
    final result = await db.query(
      'music_folders',
      where: 'LOWER(folder_path) = ?',
      whereArgs: [cleaned],
      limit: 1, // Faster when only checking existence
    );

    // If the list is not empty, the folder_path exists
    return result.isNotEmpty;
  }

  // Delete an media path from all playlists
  Future<void> deleteMediaPath(String mediaPath) async {
    final db = await database;

    await db.transaction((txn) async {
      // ----------------- Delete from favorites -----------------
      await txn.delete('favorites', where: 'path = ?', whereArgs: [mediaPath]);

      // ----------------- Delete from folders -----------------
      final folders = await txn.query('music_folders');
      for (final folder in folders) {
        final folderId = folder['id'] as int;
        final decoded = jsonDecode(folder['folder_content'] as String);
        if (decoded is! List) continue;

        final originalLength = decoded.length;
        decoded.removeWhere((e) => e['path'] == mediaPath);

        if (decoded.length == originalLength) continue; // Nothing has changed

        if (decoded.isEmpty) {
          // If the is empty, delete it
          await txn.delete(
            'music_folders',
            where: 'id = ?',
            whereArgs: [folderId],
          );
        } else {
          // Update the folder content
          await txn.update(
            'music_folders',
            {
              'folder_content': jsonEncode(decoded),
              'song_count': decoded.length,
            },
            where: 'id = ?',
            whereArgs: [folderId],
          );
        }
      }

      // ----------------- Delete from playlists -----------------
      final playlists = await txn.query('playlists');
      for (final playlist in playlists) {
        final playlistId = playlist['id'] as int;
        final decoded = jsonDecode(playlist['playlist_songs'] as String);
        if (decoded is! List) continue;

        final originalLength = decoded.length;
        decoded.removeWhere((e) => e['path'] == mediaPath);

        if (decoded.length == originalLength) continue; // Nothing changed

        await txn.update(
          'playlists',
          {'playlist_songs': jsonEncode(decoded)},
          where: 'id = ?',
          whereArgs: [playlistId],
        );
      }

      // ----------------- Delete from player persist state -----------------
      final persistState = await txn.query(
        'music_player_persist_state',
        columns: ['persistPlaylist'],
        where: 'id = ?',
        whereArgs: [1],
      );

      if (persistState.isNotEmpty) {
        final decoded = jsonDecode(
          persistState.first['persistPlaylist'] as String,
        );

        if (decoded is List) {
          decoded.removeWhere((e) => e['path'] == mediaPath);

          await txn.update(
            'music_player_persist_state',
            {'persistPlaylist': jsonEncode(decoded)},
            where: 'id = ?',
            whereArgs: [1],
          );
        }
      }
    });

    await AppDatabase.instance.autoRemoveMediaFromCurrentPlaylist(mediaPath);
  }

  Future<void> deleteDatabaseFile() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'vicyos_music.db');

    // Close the database if it is open
    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    await deleteDatabase(path);
  }

  // Access the folder music list through the folder_path
  Future<List<MediaInfo>> getFolderContentByPath(String folderPath) async {
    final db = await database;

    final result = await db.query(
      'music_folders',
      columns: ['folder_content'],
      where: 'LOWER(folder_path) = ?',
      whereArgs: [folderPath.toLowerCase()],
      limit: 1,
    );

    if (result.isEmpty) return [];

    final List decoded = jsonDecode(result.first['folder_content'] as String);

    return decoded.map((e) => MediaInfo.fromMap(e)).toList();
  }

  // Search for a media path and return its model
  Future<List<MediaInfo>> returnMediaPathAsModel(String mediaPath) async {
    final db = await AppDatabase.instance.database;

    final result = await db.query('music_folders');

    final List<MediaInfo> matches = [];

    for (final row in result) {
      final List mediaList = jsonDecode(row['folder_content'] as String);

      for (final media in mediaList) {
        final name = (media['path'] as String).toLowerCase();

        if (name.contains(mediaPath.toLowerCase())) {
          matches.add(MediaInfo.fromMap(media));
        }
      }
    }
    if (matches.isEmpty) {
    } else {}
    return matches;
  }

  // Search for media
  Future<List<MediaInfo>> searchMedia({
    required String query,
    required MediaTypeFilter mediaTypeFilter,
  }) async {
    isSearchingMediaNotifier(Searching.searching);
    final db = await AppDatabase.instance.database;

    final result = await db.query('music_folders');

    final List<MediaInfo> matches = [];

    for (final row in result) {
      final List mediaList = jsonDecode(row['folder_content'] as String);

      for (final media in mediaList) {
        final String name = (media['name'] as String).toLowerCase();
        final String type = (media['mediaType']).toLowerCase();

        if (name.contains(query.toLowerCase())) {
          if (mediaTypeFilter == MediaTypeFilter.videoOnly) {
            if (type == "video") {
              matches.add(MediaInfo.fromMap(media));
            }
          }
          if (mediaTypeFilter == MediaTypeFilter.audioOnly) {
            if (type == "audio") {
              matches.add(MediaInfo.fromMap(media));
            }
          }
          if (mediaTypeFilter == MediaTypeFilter.audioAndVideo) {
            matches.add(MediaInfo.fromMap(media));
          }
        }
      }
    }

    isSearchingMediaNotifier(
      matches.isEmpty ? Searching.nothingFound : Searching.finished,
    );
    return matches;
  }

  // Add a media to favorite
  Future<bool> addToFavorites(MediaInfo media) async {
    final db = await database;

    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM favorites'),
        ) ??
        0;

    final id = await db.insert('favorites', {
      ...media.toMap(),
      'order_index': count,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    return id > 0;
  }

  // Verify if the media has already been added to favorites
  Future<bool> isFavorite(String path) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'path = ?',
      whereArgs: [path],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  // Remove from favorites (toggle)
  Future<void> removeFromFavorites({
    required String mediaPath,
    required BuildContext context,
  }) async {
    final db = await database;

    await db.delete('favorites', where: 'path = ?', whereArgs: [mediaPath]);

    await rebuildFavoriteScreenNotifier();

    //----------- USE THIS IF YOU ALSO WANT TO REMOVE MEDIA FROM THE PLAYING QUEUE TOO ------------//

    // Check if the media is present on the playing queue...
    // and if the media present on the playing queue is in favorites...

    // Collect all of the indices I want to remove
    if (removeMediaFromFavoritesAndPlayingQueueToo) {
      final List<int> indexesToRemove = [];
      for (int i = 0; i < audioPlayer.audioSources.length; i++) {
        final playlist = audioPlayer.audioSources[i];

        if (playlist is! UriAudioSource) continue;

        final tag = playlist.tag;
        if (tag is! MediaItem) continue;

        if (playlist.uri.toFilePath() == mediaPath &&
            tag.extras?['playedFromRoute'] ==
                NavigationButtons.favorites.toString()) {
          indexesToRemove.add(i);
        }
      }

      for (final index in indexesToRemove.reversed) {
        if (audioPlayer.audioSources.length == 1) {
          if (context.mounted) {
            // Clear the player audioSources list and reset variables and te db player state
            await clearPlaylist();
          }
        } else {
          await audioPlayer.removeAudioSourceAt(index);

          // Get the current playlist index
          playbackQueueLength = audioPlayer.audioSources.length;
          rebuildPlaybackQueueLengthNotifier();

          if (index == audioPlayer.currentIndex) {
            updateMediaNameAndFolderNameManually();
          }
        }
      }
    }
    //--------------------------------------------------------------------//
  }

  // Complete Toggle (better UI)
  // Add if isn't in favorites or delete if it is in favorites table
  Future<bool> toggleFavorite({
    required MediaInfo media,
    required BuildContext context,
    required bool isFromFavoriteScreen,
  }) async {
    final exists = await isFavorite(media.path);

    if (exists) {
      if (context.mounted) {
        await removeFromFavorites(context: context, mediaPath: media.path);
      }

      return false;
    } else {
      await addToFavorites(media);
      return true;
    }
  }

  // Re-order the favorites when I drag the ordered list
  Future<void> updateFavoriteOrder(String path, int newIndex) async {
    final db = await database;

    await db.update(
      'favorites',
      {'order_index': newIndex},
      where: 'path = ?',
      whereArgs: [path],
    );
  }

  Future<void> updateFavoritesOrder(List<MediaInfo> list) async {
    final db = await database;

    for (int i = 0; i < list.length; i++) {
      await db.update(
        'favorites',
        {'order_index': i},
        where: 'path = ?',
        whereArgs: [list[i].path],
      );
    }
  }

  // Get all favorites
  Future<List<MediaInfo>> getFavorites() async {
    final db = await database;

    final result = await db.query('favorites', orderBy: 'order_index ASC');

    return result.map((e) => MediaInfo.fromMap(e)).toList();
  }

  Future<void> createEmptyPlaylist(String name) async {
    final db = await database;

    await db.insert('playlists', {
      'playlist_name': name,
      'playlist_songs': jsonEncode([]),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> createPlaylistWithMedia(String name, MediaInfo media) async {
    final db = await database;

    await db.insert('playlists', {
      'playlist_name': name,
      'playlist_songs': jsonEncode([media.toMap()]),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> addMediaToPlaylist({
    required String playlistName,
    required MediaInfo media,
  }) async {
    final db = await database;

    final result = await db.query(
      'playlists',
      columns: ['playlist_songs'],
      where: 'playlist_name = ?',
      whereArgs: [playlistName],
    );

    if (result.isEmpty) return;

    final List list = jsonDecode(result.first['playlist_songs'] as String);

    // prevent duplicate media (by path)
    final exists = list.any((e) => e['path'] == media.path);
    if (exists) return;

    list.add(media.toMap());

    await db.update(
      'playlists',
      {'playlist_songs': jsonEncode(list)},
      where: 'playlist_name = ?',
      whereArgs: [playlistName],
    );
  }

  Future<void> renamePlaylist({
    required String currentName,
    required String newName,
  }) async {
    final db = await database;

    await db.update(
      'playlists',
      {'playlist_name': newName},
      where: 'playlist_name = ?',
      whereArgs: [currentName],
    );
  }

  Future<void> deletePlaylist(String playlistName) async {
    final db = await database;

    await db.delete(
      'playlists',
      where: 'playlist_name = ?',
      whereArgs: [playlistName],
    );
  }

  Future<List<Playlists>> getAllPlaylists() async {
    final db = await database;

    final result = await db.query(
      'playlists',
      orderBy: 'id DESC', // The last created is listed first
    );

    return result.map((row) {
      final List<dynamic> decodedMedia = jsonDecode(
        row['playlist_songs'] as String,
      );

      return Playlists(
        playlistName: row['playlist_name'] as String,
        playlistMedia: decodedMedia
            .map((e) => MediaInfo.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
    }).toList();
  }

  Future<int> getPlaylistLength() async {
    final db = await database;

    final result = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM playlists'),
    );

    return result ?? 0;
  }

  Future<void> removeMediaFromPlaylist({
    required String playlistName,
    required String mediaPath,
    required BuildContext context,
  }) async {
    final db = await database;

    // 1. Get the playlist by name
    final result = await db.query(
      'playlists',
      where: 'playlist_name = ?',
      whereArgs: [playlistName],
    );

    if (result.isEmpty) return;

    // 2. Decode playlist media (JSON → List)
    final List decoded = jsonDecode(result.first['playlist_songs'] as String);

    // 3. Remove the media by its path
    decoded.removeWhere((e) => e['path'] == mediaPath);

    // 4. Update the playlist with the new list
    await db.update(
      'playlists',
      {'playlist_songs': jsonEncode(decoded)},
      where: 'playlist_name = ?',
      whereArgs: [playlistName],
    );

    await rebuildPlaylistScreenNotifier();
    await rebuildMediaListScreenNotifier();

    //----------- USE THIS IF YOU ALSO WANT TO REMOVE MEDIA FROM THE PLAYING QUEUE TOO ------------//
    // Check if the media is present on the playing queue...
    // and if the media present on the playing queue is in the playlist...

    // Collect all of the indices I want to remove
    if (removeMediaFromPlaylistAndPlayingQueueToo) {
      final List<int> indexesToRemove = [];
      for (int i = 0; i < audioPlayer.audioSources.length; i++) {
        final playlist = audioPlayer.audioSources[i];

        if (playlist is! UriAudioSource) continue;

        final tag = playlist.tag;
        if (tag is! MediaItem) continue;

        if (playlist.uri.toFilePath() == mediaPath &&
            tag.extras?['playedFromRoute'] ==
                NavigationButtons.playlists.toString()) {
          indexesToRemove.add(i);
        }
      }

      for (final index in indexesToRemove.reversed) {
        if (audioPlayer.audioSources.length == 1) {
          // Clear the player audioSources list and reset variables and te db player state
          await clearPlaylist();
        } else {
          await audioPlayer.removeAudioSourceAt(index);

          // Get the current playlist index
          playbackQueueLength = audioPlayer.audioSources.length;
          rebuildPlaybackQueueLengthNotifier();

          if (index == audioPlayer.currentIndex) {
            updateMediaNameAndFolderNameManually();
          }
        }
      }
    }
    //----------------------------------------------------------------------------------------//
  }

  //  Update the database with the new order
  Future<void> updatePlaylistOrder({
    required String playlistName,
    required List<MediaInfo> media,
  }) async {
    final db = await database;

    // Convert the list to JSON
    final List<Map<String, dynamic>> encoded = media
        .map((e) => e.toMap())
        .toList();

    await db.update(
      'playlists',
      {'playlist_songs': jsonEncode(encoded)},
      where: 'playlist_name = ?',
      whereArgs: [playlistName],
    );
  }

  Future<void> addBlocked(String path) async {
    final db = await database;
    await db.insert('blocked_sources', {
      'path': path.trim(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<String>> getAllBlockedPaths() async {
    final db = await database;

    final result = await db.query(
      'blocked_sources',
      orderBy: 'id ASC', // keeps the order the files were added
    );

    return result.map((row) => row['path'] as String).toList();
  }

  Future<void> removeBlockedPath(String path) async {
    final db = await database;

    final normalized = path.replaceAll('\\', '/').trim();

    await db.delete(
      'blocked_sources',
      where: 'path = ?',
      whereArgs: [normalized],
    );
  }

  Future<bool> isBlockedPath(String path) async {
    final db = await database;

    final normalizedPath = path.replaceAll('\\', '/').trim().toLowerCase();

    // Loads the blocklist once
    final result = await db.query('blocked_sources');
    final List<String> blockedList = result
        .map((row) => (row['path'] as String).toLowerCase())
        .toList();

    bool isBlocked = false;

    for (final blocked in blockedList) {
      final b = blocked.trim().toLowerCase();

      // Exact file
      if (normalizedPath == b) {
        isBlocked = true;
        break;
      }

      // Blocked folder (ends with /)
      if (b.endsWith("/") && b == getMediaFolderWithLastSlash(normalizedPath)) {
        // Removes the folder

        isBlocked = true;
        break;
      }
    }

    return isBlocked;
  }

  Future<bool> isBlocklistEmpty() async {
    final db = await database;

    // Gets only one item to be FASTER
    final result = await db.rawQuery("SELECT 1 FROM blocked_sources LIMIT 1");

    return result.isEmpty;
  }

  Future<void> clearBlocklist() async {
    final db = await database;

    await db.delete('blocked_sources');
  }

  // Replace an old path with a new path in favorites, playlists, and music_folders
  Future<void> replaceMediaPathFromFavoritesPlaylistsMusicFolders({
    required String oldPath,
    required String newPath,
    required String newName,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      // ----------------- Update favorites -----------------
      await txn.update(
        'favorites',
        {'path': newPath, 'name': newName},
        where: 'path = ?',
        whereArgs: [oldPath],
      );

      // ----------------- Update music folders (folder_content JSON) -----------------
      final folders = await txn.query('music_folders');
      for (final folder in folders) {
        final folderId = folder['id'] as int;
        final decoded = jsonDecode(folder['folder_content'] as String);
        if (decoded is! List) continue;

        bool changed = false;

        for (final item in decoded) {
          if (item['path'] == oldPath) {
            item['path'] = newPath;
            item['name'] = newName;
            changed = true;
          }
        }

        if (changed) {
          await txn.update(
            'music_folders',
            {'folder_content': jsonEncode(decoded)},
            where: 'id = ?',
            whereArgs: [folderId],
          );
        }
      }

      // ----------------- Update playlists (playlist_songs JSON) -----------------
      final playlists = await txn.query('playlists');
      for (final playlist in playlists) {
        final playlistId = playlist['id'] as int;
        final decoded = jsonDecode(playlist['playlist_songs'] as String);
        if (decoded is! List) continue;

        bool changed = false;

        for (final item in decoded) {
          if (item['path'] == oldPath) {
            item['path'] = newPath;
            item['name'] = newName;
            changed = true;
          }
        }

        if (changed) {
          await txn.update(
            'playlists',
            {'playlist_songs': jsonEncode(decoded)},
            where: 'id = ?',
            whereArgs: [playlistId],
          );
        }
      }
    });
  }

  Future<int> getBlockedItemsCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM blocked_sources',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getFavoriteMediaLength() async {
    final db = await database;

    final result = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM favorites'),
    );

    return result ?? 0;
  }

  // ----------- RADIO STATIONS FUNCTIONS -----------//

  // Search for a radio station and return its model
  Future<RadioStationInfo?> getRadioStationByNameAndLocationAsModel({
    required String radioStationName,
    required String radioStationLocation,
  }) async {
    final db = await database;

    final result = await db.query(
      'favorite_radio_stations',
      where: 'radioStationName = ? AND radioStationLocation = ?',
      whereArgs: [radioStationName, radioStationLocation],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return RadioStationInfo.fromMap(result.first);
    }

    return null;
  }

  // Remove radio station from favorites
  Future<bool> removeRadioStationFromFavorites({
    required BuildContext context,
    required String radioStationName,
    required String radioStationLocation,
  }) async {
    final db = await database;

    final count = await db.delete(
      'favorite_radio_stations',
      where: 'radioStationName = ? AND radioStationLocation = ?',
      whereArgs: [radioStationName, radioStationLocation],
    );

    // Delete from the radio_persist_state table if it exist there
    // and delete the radio_persist_state table if it's empty
    final persist = await db.query(
      'radio_persist_state',
      limit: 1,
    ); // Fetch persist state row

    if (persist.isNotEmpty) {
      final data = persist.first;

      final List decoded = jsonDecode(
        data['lastPlayedStationList'] as String,
      ); // Decode JSON list

      final list = decoded.map((e) => RadioStationInfo.fromMap(e)).toList();

      final initialLength = list.length; // Store initial length for comparison

      list.removeWhere(
        (station) => // Remove matching station from persist list
            station.radioStationName == radioStationName &&
            station.radioStationLocation == radioStationLocation,
      );

      if (list.length != initialLength) {
        // Check if any item was actually removed
        if (list.isEmpty) {
          await db.delete(
            'radio_persist_state',
            where: 'id = ?',
            whereArgs: [1],
          ); // Delete row if list becomes empty
        } else {
          final updatedJson = jsonEncode(
            list.map((e) => e.toMap()).toList(),
          ); // Encode updated list

          await db.update(
            'radio_persist_state',
            {
              'lastPlayedStationList': updatedJson, // Save updated JSON
            },
            where: 'id = ?',
            whereArgs: [1],
          );
        }
      }
    }

    //----------- USE THIS IF YOU ALSO WANT TO REMOVE RADIO STATION FROM THE PLAYING QUEUE TOO ------------//

    // Check if the radio station is present on the playing queue and delete it

    // Collect all of the indices I want to remove
    final List<int> indexesToRemove = [];

    for (int i = 0; i < radioPlayer.audioSources.length; i++) {
      final playlist = radioPlayer.audioSources[i];

      if (playlist is! UriAudioSource) continue;

      final tag = playlist.tag;
      if (tag is! MediaItem) continue;

      if (tag.title == radioStationName &&
          tag.album == radioStationLocation &&
          tag.extras?['playedFromRoute'] == RadioRoute.favorites.toString()) {
        indexesToRemove.add(i);
      }
    }

    for (final index in indexesToRemove.reversed) {
      if (radioPlayer.audioSources.length == 1 &&
          currentRadioRoute == RadioRoute.favorites.toString()) {
        await radioPlayer.removeAudioSourceAt(index);

        // Get the current playlist index
        playbackQueueLength = audioPlayer.audioSources.length;
        rebuildPlaybackQueueLengthNotifier();
        turnOffRadioStation();
      } else {
        await radioPlayer.removeAudioSourceAt(index);

        // Get the current playlist index
        playbackQueueLength = audioPlayer.audioSources.length;
        rebuildPlaybackQueueLengthNotifier();

        // Save radio state index position
        await AppDatabase.instance.updateStreamingIndex(currentRadioIndex);

        if (index == radioPlayer.currentIndex) {
          updateMediaNameAndFolderNameManually();
          isFavoriteRadioStationNotifier();
        }
      }
    }

    return count > 0;
  }

  // Add a radio station to favorite
  Future<bool> addToRadioStationFavorites(RadioStationInfo radioStation) async {
    final db = await database;

    final maxOrderIndex =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT MAX(order_index) FROM favorite_radio_stations',
          ),
        ) ??
        -1;

    final id = await db.insert('favorite_radio_stations', {
      ...radioStation.toMap(),
      'order_index': maxOrderIndex + 1,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    return id > 0;
  }

  // Verify if the radio station has already been added to favorites
  Future<bool> isRadioStationFavorite({
    required String radioStationName,
    required String radioStationLocation,
  }) async {
    final db = await database;

    final result = await db.query(
      'favorite_radio_stations',
      where: 'radioStationName = ? AND radioStationLocation = ?',
      whereArgs: [radioStationName, radioStationLocation],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  // Get all favorite radio station
  Future<List<RadioStationInfo>> getAllFavoriteRadioStations() async {
    final db = await database;

    final result = await db.query(
      'favorite_radio_stations',
      orderBy: 'order_index ASC',
    );

    return result.map((e) => RadioStationInfo.fromMap(e)).toList();
  }

  Future<int> getFavoriteRadioStationsLength() async {
    final db = await database;

    final result = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM favorite_radio_stations'),
    );

    return result ?? 0;
  }

  Future<void> reorderRadioStationsByIndex({
    required int oldIndex,
    required int newIndex,
  }) async {
    final db = await database;

    final list = await db.query(
      'favorite_radio_stations',
      orderBy: 'order_index ASC',
    );

    final items = list.map((e) => RadioStationInfo.fromMap(e)).toList();

    // move on the list
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);

    // Rewrite ALL order_index
    for (int i = 0; i < items.length; i++) {
      await db.update(
        'favorite_radio_stations',
        {'order_index': i},
        where: 'radioStationId = ?',
        whereArgs: [items[i].radioStationId],
      );
    }

    // Reorder the Radio current playlist
    if (radioPlayer.audioSources.isNotEmpty) {
      if (currentRadioRoute == RadioRoute.favorites.toString()) {
        radioPlayer.moveAudioSource(oldIndex, newIndex);
        updateRadioScreensNotifier();
      }
    }
  }

  Future<void> syncRadioStationCurrentQueueIDs() async {
    if (isRadioOn) {
      final sources = radioPlayer.audioSources;
      if (sources.isEmpty) return;

      final currentIndex = radioPlayer.currentIndex;

      final allStations = [
        ...radioStationListBrazil,
        ...radioStationListUnitedStates,
        ...radioStationListUnitedKingdom,
        ...radioStationListCanada,
        ...radioStationListAustralia,
      ];

      for (int i = 0; i < sources.length; i++) {
        final source = sources[i];

        if (source is! UriAudioSource) continue;

        final tag = source.tag;
        if (tag is! MediaItem) continue;

        for (final station in allStations) {
          if (station.radioStationName == tag.title &&
              station.radioStationLocation == tag.album) {
            final newSource = AudioSource.uri(
              source.uri,
              tag: tag.copyWith(id: station.radioStationId),
            );

            // Remove the old one
            await radioPlayer.removeAudioSourceAt(i);

            // Insert the new one in the same index
            await radioPlayer.insertAudioSource(i, newSource);

            if (currentIndex == i) {
              await radioPlayer.seek(Duration.zero, index: currentIndex);
            }
            break;
          }
        }
      }
    }
  }

  Future<void> syncFavoriteStationsWithList() async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Fetch all saved favorite stations from the database
    final dbStations = await db.query('favorite_radio_stations');

    // Loop through each station stored in the database
    for (final dbStation in dbStations) {
      // Extract fields from the database row
      final name = dbStation['radioStationName'] as String;
      final location = dbStation['radioStationLocation'] as String;
      final dbUrl = dbStation['radioStationUrl'] as String;
      final id = dbStation["radioStationId"] as String;

      // This will hold the matching station from the list (if found)
      RadioStationInfo? listStation;

      // Search for a matching station in the provided list
      // Matching is based on name AND location
      for (final station in allRadioStationCountryList) {
        if (station.radioStationName == name &&
            station.radioStationLocation == location) {
          listStation = station;
          break; // Stop searching once we find a match
        }
      }

      // If no matching station is found in the list,
      // it means the station is outdated → remove it from the database
      if (listStation == null) {
        await db.delete(
          'favorite_radio_stations',
          where: 'radioStationName = ? AND radioStationLocation = ?',
          whereArgs: [name, location],
        );

        continue; // Skip to the next item
      }

      // If the station exists, check if the URL has changed
      // If it's different, update it in the database
      if (listStation.radioStationUrl != dbUrl) {
        await db.update(
          'favorite_radio_stations',
          {'radioStationUrl': listStation.radioStationUrl},
          where: 'radioStationName = ? AND radioStationLocation = ?',
          whereArgs: [name, location],
        );
      }

      // Update the radioStationId because the listStation obj always generate
      // a new id using Uuid().v4() when the app is initialized.
      if (listStation.radioStationId != id) {
        await db.update(
          'favorite_radio_stations',
          {'radioStationId': listStation.radioStationId},
          where: 'radioStationName = ? AND radioStationLocation = ?',
          whereArgs: [name, location],
        );
      }
    }
  }

  Future<void> syncRadioPersistState() async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Fetch Radio Persist State row
    // limit: 1, gets only the first match from the table, to be faster
    final radioPersistState = await db.query('radio_persist_state', limit: 1);

    if (radioPersistState.isNotEmpty) {
      // I'm getting the first index because the table that I created
      // was meant to have only one index
      final data = radioPersistState.first; // it is a map

      // Create a list of strings based on the data map
      final List decoded = jsonDecode(data['lastPlayedStationList'] as String);

      // Create a decoded database RadioStationInfo list from the variable decoded
      final dbStations = decoded
          .map((e) => RadioStationInfo.fromMap(e))
          .toList();

      // List of dbStations that will be removed from DB
      List<RadioStationInfo> tempOldStations = <RadioStationInfo>[];

      // Loop through each station stored in the database
      for (RadioStationInfo dbStation in dbStations) {
        // Extract the field from the list dbStations
        final dbStationName = dbStation.radioStationName;
        final dbStationLocation = dbStation.radioStationLocation;

        // This will hold the matching station from the list (if found)
        // Warning: It is not a list it's just a variable that will save a Obj
        RadioStationInfo? listStation;

        // Search for a matching station in the provided list
        // Matching is based on name AND location
        for (final station in allRadioStationCountryList) {
          if (station.radioStationName == dbStationName &&
              station.radioStationLocation == dbStationLocation) {
            listStation = station;
            break; // Stop searching once we find a match
          }
        }

        // If no matching station is found in the list,
        // Add it to the temp List to be removed at the end
        if (listStation == null) {
          tempOldStations.add(dbStation);
          continue; // Skip to the next item in the loop
        }

        // If the obj (station) exists, update the ID
        dbStation.radioStationId = listStation.radioStationId;
      }

      // CLEAN UP:
      // Delete all the dbStations that matches the old stations name and location
      for (RadioStationInfo oldStation in tempOldStations) {
        dbStations.removeWhere(
          (station) =>
              station.radioStationName == oldStation.radioStationName &&
              station.radioStationLocation == oldStation.radioStationLocation,
        );
      }

      // Encode updated dbStations list
      final updatedJson = jsonEncode(dbStations.map((e) => e.toMap()).toList());

      // Update the database
      await db.update(
        'radio_persist_state',
        {
          'lastPlayedStationList': updatedJson, // Save updated JSON
        },
        where: 'id = ?',
        whereArgs: [1],
      );
    }
  }

  Future<void> reorderRadioPersistState({
    required int oldIndex,
    required int newIndex,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Fetch Radio Persist State row
    // limit: 1, gets only the first match from the table, to be faster
    final radioPersistState = await db.query('radio_persist_state', limit: 1);

    if (radioPersistState.isNotEmpty) {
      // I'm getting the first index because the table that I created
      // was meant to have only one index
      final data = radioPersistState.first; // it is a map

      // Create a list of strings based on the data map
      final List decoded = jsonDecode(data['lastPlayedStationList'] as String);

      // Create a decoded database RadioStationInfo list from the variable decoded
      final dbStations = decoded
          .map((e) => RadioStationInfo.fromMap(e))
          .toList();

      // move on the list (reorder)
      final item = dbStations.removeAt(oldIndex);
      dbStations.insert(newIndex, item);

      // Encode updated dbStations list
      final updatedJson = jsonEncode(dbStations.map((e) => e.toMap()).toList());

      // Update the database
      await db.update(
        'radio_persist_state',
        {
          'lastPlayedStationList': updatedJson, // Save updated JSON
        },
        where: 'id = ?',
        whereArgs: [1],
      );
    }
  }

  // Save the radio last stat
  Future<void> saveRadioState({
    required List<RadioStationInfo> stationList,
    required int streamingIndex,
    required RadioRoute route,
  }) async {
    final db = await database;

    final jsonString = jsonEncode(stationList.map((e) => e.toMap()).toList());

    await db.insert('radio_persist_state', {
      'id': 1,
      'lastPlayedStationList': jsonString,
      'streamingIndex': streamingIndex,
      'radioStationCountry': route.name,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> radioRestoreState(BuildContext context) async {
    final db = await database;

    // Query the table and get the first (and only) row
    final result = await db.query('radio_persist_state', limit: 1);

    // If no data is saved, play station based on the user's country
    if (result.isEmpty) {
      // Play the radio station based on the user's country by using the func: userCountryLocation()
      // The "isFromPowerButton" should be true here because we want to set the default tab based on the user's country (Country Code)
      if (context.mounted) {
        await playRadioStation(
          radioRoute: RadioRoute.stationList,
          context: context,
          index: 0,
          radioStationCountryList: userCountryLocation(),
          isFromPowerButton: true,
        );
      }
      return;
    }

    final data = result.first;

    // Decode JSON string into a list of maps
    final List decoded = jsonDecode(data['lastPlayedStationList'] as String);

    // Convert list of maps into List<RadioStationInfo>
    final List<RadioStationInfo> restoredStations = decoded
        .map((e) => RadioStationInfo.fromMap(e))
        .toList();

    // Restore current streaming index
    final int restoredIndex = data['streamingIndex'] as int;

    // Restore enum safely (fallback if value is invalid)
    final String routeString = data['radioStationCountry'] as String;

    final RadioRoute restoredRoute = RadioRoute.values.firstWhere(
      (e) => e.name == routeString,
      orElse: () => RadioRoute.stationList,
    );

    // Assign restored values to variables
    final List<RadioStationInfo> radioStationList = restoredStations;
    final int currentStreamingIndex = restoredIndex > radioStationList.length
        ? radioStationList.length
        : restoredIndex;
    final RadioRoute currentRadioRoute = restoredRoute;

    if (context.mounted) {
      await playRadioStation(
        radioRoute: currentRadioRoute,
        context: context,
        index: currentStreamingIndex,
        radioStationCountryList: radioStationList,
        isFromPowerButton: true,
      );
    }

    // If the current radio route is from favorites,
    // turn on the heartbeat effect after the radio is turned on
    if (currentRadioRoute == RadioRoute.favorites) {
      favoriteRadioStationHeartbeatEffect.start();
    }
  }

  // Save radio state index position
  Future<void> updateStreamingIndex(int newIndex) async {
    final db = await database;

    // Check if the table exists in SQLite
    final tableCheck = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='radio_persist_state';",
    );

    // If table does not exist, do nothing
    if (tableCheck.isEmpty) {
      return;
    }

    // Try to update the row (id = 1)
    final rowsAffected = await db.update(
      'radio_persist_state',
      {'streamingIndex': newIndex},
      where: 'id = ?',
      whereArgs: [1],
    );

    // If no rows were updated, table exists but is empty → do nothing
    if (rowsAffected == 0) {
      return;
    }
  }

  // #############################################################
  // ##############    MUSIC PLAYER PERSIST STATE    #############
  // #############################################################

  Future<void> removeFolderFromPersistPlaylist({
    required String folderPath,
  }) async {
    final db = await AppDatabase.instance.database;

    final normalizedFolder = folderPath.endsWith('/')
        ? folderPath
        : '$folderPath/';

    // Fetch the single persisted row
    final result = await db.query(
      'music_player_persist_state',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isEmpty) return;

    final row = result.first;

    // Decode JSON string into a dynamic list
    final List<dynamic> decoded = jsonDecode(row['persistPlaylist'] as String);

    // If the persist playlist state is empty, do nothing
    if (decoded.isEmpty) return;

    // Convert dynamic list into List<MediaInfo>
    List<MediaInfo> playlist = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    final playlistOriginalLength = playlist.length;

    // Remove all media that starts with the same folder path
    playlist.removeWhere((media) {
      return media.path.startsWith(normalizedFolder);
    });

    if (playlist.length == playlistOriginalLength) {
      return; // nothing changed
    }

    // If the persist playlist state is empty, reset the persist state table
    // and stop the code
    if (playlist.isEmpty) {
      await AppDatabase.instance.resetPlayerStateTable();
      return;
    }

    // Convert updated list back to JSON
    final String updatedJson = jsonEncode(
      playlist.map((e) => e.toMap()).toList(),
    );

    // Update the database with the new playlist
    await db.update(
      'music_player_persist_state',
      {'persistPlaylist': updatedJson},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> removeBlockedMediaFromPersistPlaylist() async {
    final db = await AppDatabase.instance.database;
    final bool blocklistIsEmpty = await AppDatabase.instance.isBlocklistEmpty();

    // If block list is empty stop do nothing
    if (blocklistIsEmpty) return;

    // Remove all the blocked files from the persist playlist state

    // Fetch the single persisted row
    final result = await db.query(
      'music_player_persist_state',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isEmpty) return;

    final row = result.first;

    // Decode JSON string into a dynamic list
    final List<dynamic> decoded = jsonDecode(row['persistPlaylist'] as String);

    // If the persist playlist state is empty, do nothing
    if (decoded.isEmpty) return;

    // Convert dynamic list into List<MediaInfo>
    List<MediaInfo> playlist = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    // Remove all the blocked media from the persist playlist state

    for (int i = playlist.length - 1; i >= 0; i--) {
      // Check if media is blocked
      final bool mediaIsBlocked = await AppDatabase.instance.isBlockedPath(
        playlist[i].path,
      );
      // If media is blocked remove it from the list
      if (mediaIsBlocked) {
        playlist.removeAt(i);
      }
    }

    ////
    // for (MediaInfo media in playlist) {
    //   // Check if media is blocked
    //   final bool mediaIsBlocked = await AppDatabase.instance.isBlockedPath(
    //     media.path,
    //   );
    //
    //   // If media is blocked remove it from the list
    //   if (mediaIsBlocked) {
    //     playlist.remove(media);
    //   }
    // }

    // If the persist playlist state is empty, reset the persist state table
    // and stop the code
    if (playlist.isEmpty) {
      await AppDatabase.instance.resetPlayerStateTable();
      return;
    }

    // Convert updated list back to JSON
    final String updatedJson = jsonEncode(
      playlist.map((e) => e.toMap()).toList(),
    );

    // Update the database with the new playlist
    await db.update(
      'music_player_persist_state',
      {'persistPlaylist': updatedJson},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  /////////////////// SAVE PERSIST STATE /////////////////
  Future<void> saveAddToPlayNextState({
    required dynamic media,
    required int index,
  }) async {
    // Access table
    final db = await AppDatabase.instance.database;

    // Access the table
    final playerStateTable = await db.query(
      'music_player_persist_state',
      limit: 1,
    );

    // If for any reason this table is empty, stop the code
    if (playerStateTable.isEmpty) return;

    // Select the first index from the table
    final row = playerStateTable.first;

    // Decode the list as String
    final List decoded = jsonDecode(row['persistPlaylist'] as String);

    // Create a list of MediaInfo from the decoded list
    final List<MediaInfo> dbPlaylist = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    if (media is Set<MediaInfo>) {
      if (dbPlaylist.isEmpty) {
        dbPlaylist.addAll(media);
      } else {
        dbPlaylist.insertAll(index, media);
      }
    } else if (media is List<MediaInfo>) {
      if (dbPlaylist.isEmpty) {
        dbPlaylist.addAll(media);
      } else {
        dbPlaylist.insertAll(index, media);
      }
    } else if (media is MediaInfo) {
      if (dbPlaylist.isEmpty) {
        dbPlaylist.add(media);
      } else {
        dbPlaylist.insert(index, media);
      }
    }

    //Re-encode the updated playlist
    final updatedJson = jsonEncode(dbPlaylist.map((e) => e.toMap()).toList());

    // Update
    await db.update(
      'music_player_persist_state',
      {
        'persistPlaylist': updatedJson, // Save updated JSON
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> saveAddMediaToPlaylistState({required dynamic media}) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Fetch Music Player Persist State row
    // limit: 1, gets only the first match from the table, to be faster
    final playlistPersistState = await db.query(
      'music_player_persist_state',
      columns: ['persistPlaylist'],
      limit: 1,
    );

    final row = playlistPersistState.first;

    // Decode to JSON as String string
    final List<dynamic> decoded = jsonDecode(row['persistPlaylist'] as String);

    // Convert the list of map into  Dart List<MediaInfo>
    final List<MediaInfo> dbPlaylist = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    if (media is Set<MediaInfo>) {
      // Add all the folder songs to the end of the the playlist
      dbPlaylist.addAll(media);
    } else if (media is List<MediaInfo>) {
      // Add all the folder songs to the end of the the playlist
      dbPlaylist.addAll(media);
    } else if (media is MediaInfo) {
      // Add all the folder songs to the end of the the playlist
      dbPlaylist.add(media);
    }

    //Re-encode the updated playlist
    final updatedJson = jsonEncode(dbPlaylist.map((e) => e.toMap()).toList());

    // Update
    await db.update(
      'music_player_persist_state',
      {
        'persistPlaylist': updatedJson, // Save updated JSON
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> saveAddFolderToPlaylistState({
    required List<MediaInfo> currentFolder,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Fetch Music Player Persist State row
    // limit: 1, gets only the first match from the table, to be faster
    final playlistPersistState = await db.query(
      'music_player_persist_state',
      columns: ['persistPlaylist'],
      limit: 1,
    );

    final row = playlistPersistState.first;

    // Decode JSON string into a Dart object
    final List<dynamic> decoded = jsonDecode(row['persistPlaylist'] as String);

    // Convert list of maps into List<MediaInfo>
    final List<MediaInfo> dbPlaylist = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    // Add all the folder songs to the end of the the playlist
    dbPlaylist.addAll(currentFolder);

    //Re-encode the updated playlist
    final updatedJson = jsonEncode(dbPlaylist.map((e) => e.toMap()).toList());

    // Update
    await db.update(
      'music_player_persist_state',
      {
        'persistPlaylist': updatedJson, // Save updated JSON
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> savePlayingFromFolderState({
    required List<MediaInfo> currentFolder,
    required int currentIndex,
    required String playlistName,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Convert MediaInfo list to JSON string
    final updatedJson = jsonEncode(
      currentFolder.map((e) => e.toMap()).toList(),
    );

    // Update player state row (id = 1)
    await db.update(
      'music_player_persist_state',
      {
        'persistPlaylist': updatedJson, // Save playlist JSON
        'mediaIndex': currentIndex, // Save current index
        'playingFromPlaylist': playlistName, // Save playlist name
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  /// This function will be used inside the listener
  /// that updates when the index is changed
  Future<void> saveMediaStateFromListener({
    required int currentIndex,
    required int currentMediaTotalDuration,
    required String playingFromPlaylist,
    required double currentPlayerSpeed,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Update
    await db.update(
      'music_player_persist_state',
      {
        'mediaIndex': currentIndex,
        'mediaTotalDuration': currentMediaTotalDuration,
        'playingFromPlaylist': playingFromPlaylist,
        'playerSpeed': currentPlayerSpeed,
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> saveMediaCurrentDurationState({
    required int currentDuration,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // If the audio sources is empty do nothing
    if (audioPlayer.audioSources.isEmpty) return;

    // Update
    await db.update(
      'music_player_persist_state',
      {'mediaCurrentDuration': currentDuration},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> saveMediaTotalDurationState({
    required int currentMediaTotalDuration,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Update
    await db.update(
      'music_player_persist_state',
      {'mediaTotalDuration': currentMediaTotalDuration},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> saveMediaIndexState({required int currentIndex}) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Update
    await db.update(
      'music_player_persist_state',
      {'mediaIndex': currentIndex},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // Use this in the restorePlayerStateFromDatabase function
  Future<void> forceSavePlayerState({
    String? playlistName,
    required List<MediaInfo> currentFolder,
    required int currentMediaIndex,
    required Duration currentDuration,
    required Duration mediaTotalDuration,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Convert MediaInfo list to JSON string
    final updatedJson = jsonEncode(
      currentFolder.map((e) => e.toMap()).toList(),
    );

    // Update
    await db.update(
      'music_player_persist_state',
      {
        'mediaIndex': currentMediaIndex,
        'mediaTotalDuration': mediaTotalDuration.inSeconds.toInt(),
        'mediaCurrentDuration': currentDuration.inSeconds.toInt(),
        'persistPlaylist': updatedJson,
        'playingFromPlaylist': playlistName,
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> saveReorderPlaylistState({
    required int oldIndex,
    required int newIndex,
  }) async {
    final db = await AppDatabase.instance.database;

    // Fetch the current playlist from the database
    final result = await db.query(
      'music_player_persist_state',
      columns: ['persistPlaylist'],
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    // If no data is found, exit early
    if (result.isEmpty) return;

    final jsonString = result.first['persistPlaylist'] as String;

    // Decode JSON string into a Dart List
    List<dynamic> playlist = jsonDecode(jsonString);

    // Validate indexes to avoid runtime errors
    if (oldIndex < 0 || oldIndex >= playlist.length) return;
    if (newIndex < 0 || newIndex >= playlist.length) return;

    // Remove the item from the old position
    final item = playlist.removeAt(oldIndex);

    // Insert the item into the new position
    playlist.insert(newIndex, item);

    // Encode the updated list back to JSON
    final updatedJson = jsonEncode(playlist);

    // Update the database with the new playlist order and the
    // current index
    await db.update(
      'music_player_persist_state',
      {'persistPlaylist': updatedJson},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> saveMediaPlaybackSpeedState({
    required double playbackSpeed,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Update
    await db.update(
      'music_player_persist_state',
      {'playerSpeed': playbackSpeed},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<bool> isPlaylistStateEmpty() async {
    final db = await AppDatabase.instance.database;

    final result = await db.query(
      'music_player_persist_state',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isEmpty) return true;

    final playlistJson = result.first['persistPlaylist'];

    if (playlistJson == null) return true;

    try {
      final decoded = jsonDecode(playlistJson as String);

      return decoded is List && decoded.isEmpty;
    } catch (_) {
      return true;
    }
  }

  Future<void> removeMusicFromPersistPlaylist({
    required String targetPath,
  }) async {
    final db = await AppDatabase.instance.database;

    // Fetch the single persisted row
    final result = await db.query(
      'music_player_persist_state',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isEmpty) return;

    final row = result.first;

    // Decode JSON string into a dynamic list
    final List<dynamic> decoded = jsonDecode(row['persistPlaylist'] as String);

    // Convert dynamic list into List<MediaInfo>
    final List<MediaInfo> playlist = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    // Remove the item that matches the given path
    playlist.removeWhere((item) => item.path == targetPath);

    // Convert updated list back to JSON
    final String updatedJson = jsonEncode(
      playlist.map((e) => e.toMap()).toList(),
    );

    // Update the database with the new playlist
    await db.update(
      'music_player_persist_state',
      {'persistPlaylist': updatedJson},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> resetPlayerStateTable() async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    // Update
    await db.update(
      'music_player_persist_state',
      {
        'currentLoopMode': 'CurrentLoopMode.all',
        'mediaIndex': 0,
        'mediaTotalDuration': 0,
        'mediaCurrentDuration': 0,
        'playerSpeed': 1.0,
        'persistPlaylist': '[]',
        'playingFromPlaylist': '',
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<Duration> getSavedCurrentDuration() async {
    final db = await AppDatabase.instance.database;

    final result = await db.query('music_player_persist_state', limit: 1);

    if (result.isEmpty) {
      return Duration.zero;
    }

    final row = result.first;

    final seconds = (row['mediaCurrentDuration'] as int?) ?? 0;

    return Duration(seconds: seconds);
  }

  Future<void> savePlayerLoopModeState({
    required CurrentLoopMode currentLoopMode,
  }) async {
    // Get database instance
    final db = await AppDatabase.instance.database;

    final loopModeToString = currentLoopMode.toString();
    // Update
    await db.update(
      'music_player_persist_state',
      {'currentLoopMode': loopModeToString},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<void> initRestorePlayerPersistState() async {
    // Access table
    final db = await AppDatabase.instance.database;

    // Access the table
    final playerStateTable = await db.query(
      'music_player_persist_state',
      limit: 1,
    );

    // If for any reason this table is empty, stop the code
    if (playerStateTable.isEmpty) return;

    // Select the first index from the table
    final row = playerStateTable.first;

    // GET STATE FIELDS FROM DB

    final currentLoopMode = row['currentLoopMode'] as String;
    final mediaIndex = row['mediaIndex'] as int;
    final mediaTotalDuration = Duration(
      seconds: row['mediaTotalDuration'] as int,
    );
    final mediaCurrentDuration = Duration(
      seconds: row['mediaCurrentDuration'] as int,
    );
    final playerSpeed = row['playerSpeed'] as double;
    final mediaPlayingFromPlaylist = row['playingFromPlaylist'] as String;

    // Decode the list as String
    final List decoded = jsonDecode(row['persistPlaylist'] as String);

    // Create a list of MediaInfo from the decoded list
    final List<MediaInfo> dbPlaylist = decoded
        .map((e) => MediaInfo.fromMap(e))
        .toList();

    // If the playlist is empty stop the code
    if (dbPlaylist.isEmpty) return;

    // print(row);

    ///////////////////////////////////////////
    ////    RESTORE PLAYER STATE FROM DB   ////
    ///////////////////////////////////////////

    // Restore player shuffle mode
    await restoreMediaPlayerLoopMode(loopMode: currentLoopMode);

    currentMediaDurationPosition = mediaCurrentDuration;
    playbackQueueLength = dbPlaylist.length;
    rebuildPlaybackQueueLengthNotifier();

    // LOAD SONGS TO AUDIO PLAYER PLAYLIST
    await restorePlayerStateFromDatabase(
      playbackSpeed: playerSpeed,
      currentFolder: dbPlaylist,
      currentMediaIndex: mediaIndex,
      playlistName: mediaPlayingFromPlaylist,
      currentDuration: mediaCurrentDuration, // Important
      mediaTotalDuration: mediaTotalDuration,
      preLoadPlayer: true,
      dbPlaylistLength: dbPlaylist.length,
    );
  }

  // Get all radio stations based on a country via enum
  Future<List<RadioStationInfo>> getRadiosByCountry(
    RadioCountries country,
  ) async {
    try {
      final db = await AppDatabase.instance.database;

      final maps = await db.query(
        'radio_stations',
        where: 'radioStationCountry = ?',
        whereArgs: [country.name],
      );

      return maps.map((map) => RadioStationInfo.fromMap(map)).toList();
    } catch (e, stackTrace) {
      // Optional: log for debug
      debugPrint('Error fetching radios: $e');
      debugPrint(stackTrace.toString());

      return []; // Always return an empty list if there's an error.
    }
  }

  Future<void> removeAllRadioStations() async {
    try {
      final db = await AppDatabase.instance.database;

      await db.delete('radio_stations');
    } catch (e, stackTrace) {
      debugPrint('Error clearing radio_stations: $e');
      debugPrint(stackTrace.toString());
    }
  }

  // Get the radio upgrading status
  Future<RadioUpgradingStatus> getRadioUpgradingStatus() async {
    try {
      final db = await AppDatabase.instance.database;

      final result = await db.query(
        'radio_metadata',
        columns: ['upgrading_status'],
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (result.isEmpty) {
        return RadioUpgradingStatus.none;
      }

      final value = result.first['upgrading_status'] as String?;

      return RadioUpgradingStatus.values.firstWhere(
        (e) => e.name == value,
        orElse: () => RadioUpgradingStatus.none,
      );
    } catch (e, stackTrace) {
      debugPrint('Error getting upgrading_status: $e');
      debugPrint(stackTrace.toString());

      return RadioUpgradingStatus.none;
    }
  }

  // Set the upgrading status
  Future<void> setRadioUpgradingStatus(RadioUpgradingStatus status) async {
    try {
      final db = await AppDatabase.instance.database;

      await db.update(
        'radio_metadata',
        {'upgrading_status': status.name},
        where: 'id = ?',
        whereArgs: [1],
      );
    } catch (e, stackTrace) {
      debugPrint('Error setting upgrading_status: $e');
      debugPrint(stackTrace.toString());
    }
  }

  Future<void> updateRadioMetadata(int version) async {
    final db = await AppDatabase.instance.database;

    final count = await db.update(
      'radio_metadata',
      {'radio_local_version': version},
      where: 'id = ?',
      whereArgs: [1],
    );

    // If it doesn't exist, create it
    if (count == 0) {
      await db.insert('radio_metadata', {
        'id': 1,
        'radio_local_version': version,
      });
    }
  }

  Future<int> getRadioLocalVersion() async {
    try {
      final db = await AppDatabase.instance.database;

      final result = await db.query(
        'radio_metadata',
        columns: ['radio_local_version'],
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (result.isEmpty) {
        return 1;
      }

      final value = result.first['radio_local_version'];

      return (value is int) ? value : int.tryParse(value.toString()) ?? 1;
    } catch (e, stackTrace) {
      debugPrint('Error getting radio_local_version: $e');
      debugPrint(stackTrace.toString());

      return 1;
    }
  }

  Future<void> searchForRadioStationUpdates({
    required BuildContext context,
  }) async {
    if (await hasInternet() && !streamRecorder.isRecording) {
      // Get the manifest version from Github
      // It will return 1 or 2...
      // If there is an error, it will return "" an empty string
      final int manifestVersion = await fetchManifestVersion();

      // Get the radio_local_version
      final int radioLocalVersion = await getRadioLocalVersion();

      // Get the radio manifest last local version
      RadioStationLastLocalManifestBranch radioStationLastLocalManifestBranch =
          await getRadioManifestLocalBranch();

      // Print for testing
      // print(
      //   "\n\nLocal version: $radioLocalVersion \nOnline version: $manifestVersion \nManifest Branch $radioStationLastLocalManifestBranch \n$isRadioStationsInternalTesting",
      // );

      //
      if (isRadioStationsInternalTesting == false &&
          radioStationLastLocalManifestBranch == .main) {
        // If the online version is grater or lower then local update the database
        if (manifestVersion > radioLocalVersion ||
            manifestVersion < radioLocalVersion) {
          if (context.mounted) {
            await updateRadioStation(
              manifestVersion: manifestVersion,
              context: context,
              saveManifestBranch: .main,
            );
          }
        }

        return;
      }

      //
      if (isRadioStationsInternalTesting == true &&
          radioStationLastLocalManifestBranch == .testing) {
        // If the online version is grater or lower then local update the database
        if (manifestVersion > radioLocalVersion ||
            manifestVersion < radioLocalVersion) {
          if (context.mounted) {
            await updateRadioStation(
              manifestVersion: manifestVersion,
              context: context,
              saveManifestBranch: .testing,
            );
          }
        }

        return;
      }

      //
      if (isRadioStationsInternalTesting == false &&
          radioStationLastLocalManifestBranch == .testing) {
        // Update the radio stations and update the radio station local manifest branch
        if (context.mounted) {
          await updateRadioStation(
            manifestVersion: manifestVersion,
            context: context,
            saveManifestBranch: .main,
          );
        }

        return;
      }

      //
      if (isRadioStationsInternalTesting == true &&
          radioStationLastLocalManifestBranch == .main) {
        // Update the radio stations and update the radio station local manifest branch
        if (context.mounted) {
          await updateRadioStation(
            manifestVersion: manifestVersion,
            context: context,
            saveManifestBranch: .testing,
          );
        }

        return;
      }
    }
  }

  Future<void> updateRadioStation({
    required int manifestVersion,
    required BuildContext context,
    required RadioStationLastLocalManifestBranch saveManifestBranch,
  }) async {
    isUpdatingRadioStations = true;
    final db = await AppDatabase.instance.database;
    final String branchVersion = isRadioStationsInternalTesting
        ? "testing"
        : "main";

    final urls = [
      'https://raw.githubusercontent.com/VicyosMusicPlayerPlugins/vicyos_radio_stations_update_manifest/$branchVersion/countries/radio_stations_australia.json',
      'https://raw.githubusercontent.com/VicyosMusicPlayerPlugins/vicyos_radio_stations_update_manifest/$branchVersion/countries/radio_stations_brazil.json',
      'https://raw.githubusercontent.com/VicyosMusicPlayerPlugins/vicyos_radio_stations_update_manifest/$branchVersion/countries/radio_stations_canada.json',
      'https://raw.githubusercontent.com/VicyosMusicPlayerPlugins/vicyos_radio_stations_update_manifest/$branchVersion/countries/radio_stations_united_kingdom.json',
      'https://raw.githubusercontent.com/VicyosMusicPlayerPlugins/vicyos_radio_stations_update_manifest/$branchVersion/countries/radio_stations_united_states.json',
    ];

    final uuid = Uuid();

    // Local helper to convert enum to string
    String enumToStringRadioUpgradingStatus(RadioUpgradingStatus status) {
      return status.toString().split('.').last;
    }

    String enumToStringLocalManifestBranch(
      RadioStationLastLocalManifestBranch status,
    ) {
      return status.toString().split('.').last;
    }

    try {
      // 1. Download all JSON files in parallel
      final responses = await Future.wait(
        urls.map((url) => http.get(Uri.parse(url))),
      );

      // Validate all responses
      for (final res in responses) {
        if (res.statusCode != 200) {
          throw Exception('Failed to download JSON');
        }
      }

      // Show radio station updating card
      if (context.mounted) {
        updatingRadioStationCard(context);
      }

      // 2. Mark database as upgrading
      await db.update('radio_metadata', {
        'upgrading_status': enumToStringRadioUpgradingStatus(
          RadioUpgradingStatus.upgrading,
        ),
        'current_manifest_branch': enumToStringLocalManifestBranch(
          saveManifestBranch,
        ),
      }, where: 'id = 1');

      // 3. Merge all downloaded data into a single list
      final List<Map<String, dynamic>> radios = [];

      for (final res in responses) {
        final List data = jsonDecode(res.body);

        for (final e in data) {
          radios.add({
            'radioStationId': uuid.v4(),
            'radioStationCountry': e['country'],
            'radioStationName': e['name'],
            'radioStationLocation': e['location'],
            'radioStationUrl': e['streamUrl'],
            'radioStationLogo': null,
            'radioStationStatus': null,
          });
        }
      }

      // if (isRadioOn) {
      //   await turnOffRadioStation();
      // }

      // 4. Clear existing radio stations table
      await db.delete('radio_stations');

      // 5. Insert all radios using a batch (faster and safer)
      final batch = db.batch();

      for (final radio in radios) {
        batch.insert('radio_stations', radio);
      }

      await batch.commit(noResult: true);

      // 6. Update metadata as success and set new version
      await db.update('radio_metadata', {
        'upgrading_status': enumToStringRadioUpgradingStatus(
          RadioUpgradingStatus.success,
        ),
        'radio_local_version': manifestVersion,
      }, where: 'id = 1');

      // Reload all radio stations from DB to memory
      await loadRadioStationsFromDB();

      // Show radio station updating card
      if (context.mounted) {
        updatingRadioStationSuccessfullyCard(context);
      }

      // Re-sync favorite radio stations and URLs
      await AppDatabase.instance.syncFavoriteStationsWithList();

      // Re-sync radio current queue IDs
      // To fix the radio listview leading and trailing icons
      await AppDatabase.instance.syncRadioStationCurrentQueueIDs();

      // Update the radio screen
      updateRadioScreensNotifier();
      radioCountriesTabBarNotifier();

      // Update the radio favorite bottom sheet
      isFavoriteRadioStationNotifier();

      isUpdatingRadioStations = false;
    } catch (e) {
      // 7. Mark error if anything fails
      await db.update('radio_metadata', {
        'upgrading_status': enumToStringRadioUpgradingStatus(
          RadioUpgradingStatus.error,
        ),
      }, where: 'id = 1');

      // Restore radio stations, if local upgrading status hasn't been successful
      await AppDatabase.instance.restoreRadioStation();

      // Show radio station updating card
      if (context.mounted) {
        updatingRadioStationErrorCard(context);
      }

      isUpdatingRadioStations = false;
      rethrow;
    }
    isUpdatingRadioStations = false;
  }

  /// This function is going to be used when the update process fails
  /// Like: User closes the app, app force closes, user's device restart, interrupting the radio stations update
  Future<void> restoreRadioStation() async {
    final db = await AppDatabase.instance.database;
    final batch = db.batch();

    // Local helper to convert enum to string
    String enumToString(RadioUpgradingStatus status) {
      return status.toString().split('.').last;
    }

    // 1. Clear existing radio stations table
    await db.delete('radio_stations');

    // ---------------------------------------------
    // 2) Insert initial radio stations
    // ---------------------------------------------
    final allRadios = [
      ...radioStationsBrazil,
      ...radioStationsUSA,
      ...radioStationsUK,
      ...radioStationsCanada,
      ...radioStationsAustralia,
    ];

    // Add all radio station to the Database on first start
    for (final radio in allRadios) {
      batch.insert(
        'radio_stations',
        radio.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);

    // 6. Update metadata as success and set new version
    await db.update('radio_metadata', {
      'upgrading_status': enumToString(RadioUpgradingStatus.success),
    }, where: 'id = 1');

    // Reload all radio stations from DB to memory
    await loadRadioStationsFromDB();

    // Re-sync radio current queue IDs
    // To fix the radio listview leading and trailing icons
    await AppDatabase.instance.syncRadioStationCurrentQueueIDs();

    // Update the radio screen
    updateRadioScreensNotifier();
    radioCountriesTabBarNotifier();

    // Re-sync favorite radio stations and URLs
    AppDatabase.instance.syncFavoriteStationsWithList();

    // Update the radio favorite bottom sheet
    isFavoriteRadioStationNotifier();
  }

  // Get the local radio manifest  branch
  Future<RadioStationLastLocalManifestBranch>
  getRadioManifestLocalBranch() async {
    try {
      final db = await AppDatabase.instance.database;

      final result = await db.query(
        'radio_metadata',
        columns: ['current_manifest_branch'],
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (result.isEmpty) {
        return RadioStationLastLocalManifestBranch.main;
      }

      final value = result.first['current_manifest_branch'] as String?;

      return RadioStationLastLocalManifestBranch.values.firstWhere(
        (e) => e.name == value,
        orElse: () => RadioStationLastLocalManifestBranch.main,
      );
    } catch (e, stackTrace) {
      debugPrint('Error getting radio_local_manifest_branch: $e');
      debugPrint(stackTrace.toString());

      return RadioStationLastLocalManifestBranch.main;
    }
  }

  // Set the local radio manifest branch
  Future<void> setRadioManifestLocalBranch(
    RadioStationLastLocalManifestBranch status,
  ) async {
    try {
      final db = await AppDatabase.instance.database;

      await db.update(
        'radio_metadata',
        {'current_manifest_branch': status.name},
        where: 'id = ?',
        whereArgs: [1],
      );
    } catch (e, stackTrace) {
      debugPrint('Error setting radio_local_manifest_branch: $e');
      debugPrint(stackTrace.toString());
    }
  }

  // ---------- EXPORT AND IMPORT PLAYLISTS AND FAVORITES ---------------

  Future<bool> exportFavoritesBackup(BuildContext context) async {
    const MethodChannel backupChannel = MethodChannel('vicyos.backup.channel');

    try {
      // Fetch all favorites.
      final favorites = await getFavorites();

      // Create M3U content.
      final buffer = StringBuffer();

      buffer.writeln('#VICYOS_BACKUP');
      buffer.writeln('#VERSION:1');
      buffer.writeln('#TYPE:FAVORITES');
      buffer.writeln('#EXTM3U');

      for (final media in favorites) {
        buffer.writeln(media.path);
      }

      // Convert M3U content to UTF-8 bytes.
      final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));

      if (!context.mounted) {
        return false;
      }

      final fileName =
          'Vicyos_${AppLocalizations.of(context)!.favorites.toLowerCase()}.m3u';

      // Android native SAF handles folder selection and file creation.
      final result = await backupChannel.invokeMethod<bool>('exportBackup', {
        'fileName': fileName,
        'bytes': bytes,
      });

      return result ?? false;
    } catch (e) {
      debugPrint('Error exporting favorites backup: $e');

      return false;
    }
  }

  Future<bool> importFavoritesBackupAndMerge({
    required BuildContext context,
  }) async {
    try {
      // Pick Vicyos backup file.
      final result = await FilePicker.pickFile(
        dialogTitle: 'Import favorites',
        type: FileType.custom,
        allowedExtensions: ['m3u', 'm3u8'],
      );

      favoriteScreenStatus = LoadingScreenStatus.loading;
      await rebuildFavoriteScreenNotifier();

      if (result == null) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();
        return false;
      }

      final filePath = result.path;

      // Make sure the selected file is accessible.
      if (filePath == null || filePath.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Could not access Vicyos backup file.');
        return false;
      }

      final file = File(filePath);

      // Make sure the file exists.
      if (!await file.exists()) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Vicyos backup file does not exist.');
        return false;
      }

      // Read backup bytes.
      final bytes = await file.readAsBytes();

      // Make sure the backup is not empty.
      if (bytes.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Vicyos backup file is empty.');
        return false;
      }

      // Vicyos backup files are always UTF-8.
      final String content;

      try {
        content = utf8.decode(bytes);
      } catch (e) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Invalid Vicyos backup encoding.');
        return false;
      }

      // Split backup into lines.
      final List<String> lines = const LineSplitter().convert(content);

      // Extract Android media paths.
      final List<String> importedPaths = [];

      // Prevent duplicate paths.
      final Set<String> addedPaths = {};

      for (final line in lines) {
        final path = line.trim();

        // Ignore empty lines.
        if (path.isEmpty) {
          continue;
        }

        // Ignore Vicyos/M3U metadata.
        if (path.startsWith('#')) {
          continue;
        }

        // Only accept Android internal storage paths.
        if (!path.startsWith('/storage/emulated/')) {
          debugPrint('Ignored invalid backup path: $path');
          continue;
        }

        // Ignore duplicate paths.
        if (!addedPaths.add(path)) {
          continue;
        }

        importedPaths.add(path);

        favoriteScreenStatus = LoadingScreenStatus.loading;
        await rebuildFavoriteScreenNotifier();
      }

      // Make sure the backup contains media paths.
      if (importedPaths.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Vicyos backup contains no valid media paths.');
        return false;
      }

      // Get the real media information from Android MediaStore.
      final List<MediaInfo> fetchedMediaList =
          await MediaFetcher.fetchMediaFromM3u(importedPaths: importedPaths);

      // Restore the original order from the backup file.
      final Map<String, MediaInfo> mediaByPath = {
        for (final media in fetchedMediaList) media.path: media,
      };

      final List<MediaInfo> mediaList = importedPaths
          .map((path) => mediaByPath[path])
          .whereType<MediaInfo>()
          .toList();

      // None of the media was found on this device.
      if (mediaList.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('No media from the backup was found on this device.');
        return false;
      }

      final db = await database;

      // Get the current highest order index.
      final List<Map<String, Object?>> orderResult = await db.rawQuery('''
      SELECT MAX(order_index) AS max_order
      FROM favorites
      ''');

      final int currentMaxOrder = orderResult.first['max_order'] as int? ?? -1;

      int nextOrderIndex = currentMaxOrder + 1;

      // Get all paths that are already in favorites.
      final List<Map<String, Object?>> existingFavorites = await db.query(
        'favorites',
        columns: ['path'],
      );

      final Set<String> existingPaths = existingFavorites
          .map((favorite) => favorite['path'] as String)
          .toSet();

      int importedCount = 0;

      // Add imported media preserving backup order.
      for (final media in mediaList) {
        // Ignore media that is already in favorites.
        if (existingPaths.contains(media.path)) {
          continue;
        }

        await db.insert('favorites', {
          'path': media.path,
          'name': media.name,
          'size': media.size,
          'mediaType': media.mediaType,
          'extension': media.extension,
          'duration': media.duration,
          'albumArt': media.albumArt,
          'mediaRoute': media.mediaRoute,
          'order_index': nextOrderIndex,
        });

        existingPaths.add(media.path);

        nextOrderIndex++;
        importedCount++;
      }

      debugPrint(
        'Favorites backup merged successfully. '
        '$importedCount new media files added.',
      );

      favoriteScreenStatus = LoadingScreenStatus.finished;
      await rebuildFavoriteScreenNotifier();

      if (context.mounted) {
        addedToAPlaylistSnackBar(
          text: AppLocalizations.of(context)!.favorites,

          message: AppLocalizations.of(
            context,
          )!.favorites_imported_successfully,
          context: context,
        );
      }
      return true;
    } catch (e) {
      debugPrint('Error merging favorites backup: $e');

      favoriteScreenStatus = LoadingScreenStatus.finished;
      await rebuildFavoriteScreenNotifier();
      return false;
    }
  }

  Future<bool> importFavoritesBackupAndOverwrite({
    required BuildContext context,
  }) async {
    try {
      // Pick Vicyos backup file.
      final result = await FilePicker.pickFile(
        dialogTitle: 'Import favorites',
        type: FileType.custom,
        allowedExtensions: ['m3u', 'm3u8'],
      );

      favoriteScreenStatus = LoadingScreenStatus.loading;
      await rebuildFavoriteScreenNotifier();

      if (result == null) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();
        return false;
      }

      final filePath = result.path;

      // Make sure the selected file is accessible.
      if (filePath == null || filePath.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Could not access Vicyos backup file.');
        return false;
      }

      final file = File(filePath);

      // Make sure the file exists.
      if (!await file.exists()) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Vicyos backup file does not exist.');
        return false;
      }

      // Read backup bytes.
      final bytes = await file.readAsBytes();

      // Make sure the backup is not empty.
      if (bytes.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Vicyos backup file is empty.');
        return false;
      }

      // Vicyos backup files are always UTF-8.
      final String content;

      try {
        content = utf8.decode(bytes);
      } catch (e) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Invalid Vicyos backup encoding.');
        return false;
      }

      // Split backup into lines.
      final List<String> lines = const LineSplitter().convert(content);

      // Extract Android media paths.
      final List<String> importedPaths = [];

      // Prevent duplicate paths.
      final Set<String> addedPaths = {};

      for (final line in lines) {
        final path = line.trim();

        // Ignore empty lines.
        if (path.isEmpty) {
          continue;
        }

        // Ignore Vicyos/M3U metadata.
        if (path.startsWith('#')) {
          continue;
        }

        // Only accept Android internal storage paths.
        if (!path.startsWith('/storage/emulated/')) {
          debugPrint('Ignored invalid backup path: $path');
          continue;
        }

        // Ignore duplicate paths.
        if (!addedPaths.add(path)) {
          continue;
        }

        importedPaths.add(path);

        favoriteScreenStatus = LoadingScreenStatus.loading;
        await rebuildFavoriteScreenNotifier();
      }

      // Make sure the backup contains media paths.
      if (importedPaths.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('Vicyos backup contains no valid media paths.');
        return false;
      }

      // Get the real media information from Android MediaStore.
      final List<MediaInfo> fetchedMediaList =
          await MediaFetcher.fetchMediaFromM3u(importedPaths: importedPaths);

      // Restore the original order from the backup file.
      final Map<String, MediaInfo> mediaByPath = {
        for (final media in fetchedMediaList) media.path: media,
      };

      final List<MediaInfo> mediaList = importedPaths
          .map((path) => mediaByPath[path])
          .whereType<MediaInfo>()
          .toList();

      // None of the media was found on this device.
      if (mediaList.isEmpty) {
        favoriteScreenStatus = LoadingScreenStatus.finished;
        await rebuildFavoriteScreenNotifier();

        debugPrint('No media from the backup was found on this device.');
        return false;
      }

      // All validations have passed.
      // Delete all current favorites before importing the new list.
      final db = await database;
      await db.delete('favorites');

      // Add imported media to favorites.
      for (final media in mediaList) {
        await addToFavorites(media);
      }

      debugPrint(
        'Favorites backup overwritten successfully. '
        '${mediaList.length} media files found.',
      );

      favoriteScreenStatus = LoadingScreenStatus.finished;
      await rebuildFavoriteScreenNotifier();

      if (context.mounted) {
        addedToAPlaylistSnackBar(
          text: AppLocalizations.of(context)!.favorites,

          message: AppLocalizations.of(
            context,
          )!.favorites_imported_successfully,
          context: context,
        );
      }
      return true;
    } catch (e) {
      debugPrint('Error overwriting favorites backup: $e');

      favoriteScreenStatus = LoadingScreenStatus.finished;
      await rebuildFavoriteScreenNotifier();
      return false;
    }
  }

  Future<bool> importPlaylistFromM3u({required BuildContext context}) async {
    try {
      // Pick M3U / M3U8 playlist file.
      final result = await FilePicker.pickFile(
        dialogTitle: 'Import playlist',
        type: FileType.custom,
        allowedExtensions: ['m3u', 'm3u8'],
      );

      // User canceled the FilePicker.
      if (result == null) {
        return false;
      }

      playlistScreenStatus = LoadingScreenStatus.loading;
      await rebuildPlaylistScreenNotifier();

      final filePath = result.path;

      // Make sure the selected file is accessible.
      if (filePath == null || filePath.isEmpty) {
        debugPrint('Could not access playlist file.');

        playlistScreenStatus = LoadingScreenStatus.finished;
        await rebuildPlaylistScreenNotifier();

        return false;
      }

      final file = File(filePath);

      // Make sure the file exists.
      if (!await file.exists()) {
        debugPrint('Playlist file does not exist.');

        playlistScreenStatus = LoadingScreenStatus.finished;
        await rebuildPlaylistScreenNotifier();
        return false;
      }

      // Get playlist name from the file name.
      //
      // Example:
      // /storage/emulated/0/Download/Rock Playlist.m3u
      //
      // becomes:
      // Rock Playlist
      final String playlistName = basenameWithoutExtension(filePath);

      final db = await database;

      // Check if a playlist with the same name already exists.
      final existingPlaylist = await db.query(
        'playlists',
        columns: ['playlist_name'],
        where: 'playlist_name = ?',
        whereArgs: [playlistName],
        limit: 1,
      );

      // Stop the import if the playlist already exists.
      if (existingPlaylist.isNotEmpty) {
        debugPrint('Playlist already exists: $playlistName');

        if (context.mounted) {
          renamePlaylistSnackBar(
            text: AppLocalizations.of(context)!.playlist_not_imported,
            message: AppLocalizations.of(context)!.playlist_already_exists,
            context: context,
          );
        }

        playlistScreenStatus = LoadingScreenStatus.finished;
        await rebuildPlaylistScreenNotifier();

        return false;
      }

      // Read playlist bytes.
      final bytes = await file.readAsBytes();

      // If the file is completely empty,
      // create an empty playlist using the file name.
      if (bytes.isEmpty) {
        await db.insert('playlists', {
          'playlist_name': playlistName,
          'playlist_songs': jsonEncode([]),
        }, conflictAlgorithm: ConflictAlgorithm.ignore);

        debugPrint('Empty playlist imported: $playlistName');

        playlistScreenStatus = LoadingScreenStatus.finished;
        await rebuildPlaylistScreenNotifier();
        return true;
      }

      // M3U / M3U8 files should be UTF-8.
      final String content;

      try {
        content = utf8.decode(bytes);
      } catch (e) {
        debugPrint('Invalid playlist encoding.');

        playlistScreenStatus = LoadingScreenStatus.finished;
        await rebuildPlaylistScreenNotifier();
        return false;
      }

      // Split playlist into lines.
      final List<String> lines = const LineSplitter().convert(content);

      // Media paths found inside the playlist.
      final List<String> importedPaths = [];

      // Used to prevent duplicate paths.
      final Set<String> addedPaths = {};

      for (final line in lines) {
        final path = line.trim();

        // Ignore empty lines.
        if (path.isEmpty) {
          continue;
        }

        // Ignore M3U metadata.
        //
        // Example:
        // #EXTM3U
        // #EXTINF:123,Song name
        if (path.startsWith('#')) {
          continue;
        }

        // Only accept Android internal storage paths.
        if (!path.startsWith('/storage/emulated/')) {
          debugPrint('Ignored invalid playlist path: $path');
          continue;
        }

        // Ignore duplicate paths.
        if (!addedPaths.add(path)) {
          debugPrint('Ignored duplicate playlist path: $path');
          continue;
        }

        importedPaths.add(path);
      }

      // The playlist contains no valid media paths.
      //
      // Create it anyway as an empty playlist.
      if (importedPaths.isEmpty) {
        await db.insert('playlists', {
          'playlist_name': playlistName,
          'playlist_songs': jsonEncode([]),
        }, conflictAlgorithm: ConflictAlgorithm.ignore);

        debugPrint('Playlist imported without media: $playlistName');

        playlistScreenStatus = LoadingScreenStatus.finished;
        await rebuildPlaylistScreenNotifier();
        return true;
      }

      // Get the real MediaInfo objects from Android MediaStore.
      final List<MediaInfo> fetchedMediaList =
          await MediaFetcher.fetchMediaFromM3u(importedPaths: importedPaths);

      // Create a map using the media path as the key.
      //
      // This allows us to restore the exact order
      // from the original M3U file.
      final Map<String, MediaInfo> mediaByPath = {
        for (final media in fetchedMediaList) media.path: media,
      };

      // Restore the original playlist order.
      //
      // Paths that were not found on this device
      // are automatically ignored.
      final List<MediaInfo> mediaList = importedPaths
          .map((path) => mediaByPath[path])
          .whereType<MediaInfo>()
          .toList();

      // None of the media from the M3U file
      // was found on this device.
      //
      // Create the playlist anyway, but empty.
      if (mediaList.isEmpty) {
        await db.insert('playlists', {
          'playlist_name': playlistName,
          'playlist_songs': jsonEncode([]),
        }, conflictAlgorithm: ConflictAlgorithm.ignore);

        debugPrint(
          'Playlist imported, but no media was found on this device: '
          '$playlistName',
        );

        playlistScreenStatus = LoadingScreenStatus.finished;
        await rebuildPlaylistScreenNotifier();
        return true;
      }

      // Create the playlist and save all found media.
      await db.insert('playlists', {
        'playlist_name': playlistName,
        'playlist_songs': jsonEncode(
          mediaList.map((media) => media.toMap()).toList(),
        ),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);

      debugPrint(
        'Playlist imported successfully: '
        '$playlistName (${mediaList.length} media files)',
      );

      playlistScreenStatus = LoadingScreenStatus.finished;
      await rebuildPlaylistScreenNotifier();

      if (context.mounted) {
        addedToAPlaylistSnackBar(
          text: playlistName,

          message: AppLocalizations.of(context)!.imported_successfully,
          context: context,
        );
      }
      return true;
    } catch (e) {
      debugPrint('Error importing playlist: $e');

      playlistScreenStatus = LoadingScreenStatus.finished;
      await rebuildPlaylistScreenNotifier();
      return false;
    }
  }

  Future<bool> exportPlaylistBackup({
    required BuildContext context,
    required String playlistName,
  }) async {
    const MethodChannel backupChannel = MethodChannel('vicyos.backup.channel');

    try {
      final db = await database;

      // Get the playlist from the database.
      final result = await db.query(
        'playlists',
        columns: ['playlist_songs'],
        where: 'playlist_name = ?',
        whereArgs: [playlistName],
        limit: 1,
      );

      // Playlist does not exist.
      if (result.isEmpty) {
        debugPrint('Playlist not found: $playlistName');
        return false;
      }

      // Decode playlist media.
      final List decoded = jsonDecode(result.first['playlist_songs'] as String);

      // Create M3U content.
      final buffer = StringBuffer();

      buffer.writeln('#VICYOS_BACKUP');
      buffer.writeln('#VERSION:1');
      buffer.writeln('#TYPE:PLAYLIST');
      buffer.writeln('#EXTM3U');

      // Prevent duplicate paths.
      final Set<String> addedPaths = {};

      for (final item in decoded) {
        final media = MediaInfo.fromMap(Map<String, dynamic>.from(item));

        final path = media.path.trim();

        // Ignore empty paths.
        if (path.isEmpty) {
          debugPrint('Ignored empty playlist path.');
          continue;
        }

        // Prevent duplicate paths.
        if (!addedPaths.add(path)) {
          debugPrint('Ignored duplicate playlist path: $path');
          continue;
        }

        // Save only the media path.
        buffer.writeln(path);
      }

      // Convert M3U content to UTF-8 bytes.
      final bytes = Uint8List.fromList(utf8.encode(buffer.toString()));

      if (!context.mounted) {
        return false;
      }

      // Use the playlist name as the M3U file name.
      final fileName = '$playlistName.m3u';

      // Android native SAF handles folder selection and file creation.
      final exportResult = await backupChannel.invokeMethod<bool>(
        'exportBackup',
        {'fileName': fileName, 'bytes': bytes},
      );

      if (exportResult == true) {
        debugPrint(
          'Playlist exported successfully: '
          '$playlistName (${addedPaths.length} paths)',
        );
      }

      return exportResult ?? false;
    } catch (e) {
      debugPrint('Error exporting playlist: $e');
      return false;
    }
  }

  //---------------------------------------------------------------------

  Future<bool> isFavoritesEmpty() async {
    final db = await database;

    final result = await db.rawQuery('SELECT 1 FROM favorites LIMIT 1');

    return result.isEmpty;
  }

  // Create database
  Future _createDB(Database db, int version) async {
    // ---------------------------------------------
    // 1) Music folders (JSON based)
    // ---------------------------------------------
    await db.execute('''
    CREATE TABLE music_folders (
     id INTEGER PRIMARY KEY AUTOINCREMENT,
      folder_name TEXT NOT NULL,
      folder_path TEXT UNIQUE NOT NULL,
      song_count INTEGER NOT NULL,
      video_count INTEGER NOT NULL,
      folder_content TEXT NOT NULL,
      media_type_filter TEXT NOT NULL   
    );
  ''');

    // ---------------------------------------------
    // 2) Playlists (JSON based, can be empty)
    // ---------------------------------------------
    await db.execute('''
    CREATE TABLE playlists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      playlist_name TEXT UNIQUE NOT NULL,
      playlist_songs TEXT NOT NULL
    );
  ''');

    // ---------------------------------------------
    // 3) Favorites
    // ---------------------------------------------
    await db.execute('''
    CREATE TABLE favorites (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      path TEXT NOT NULL UNIQUE,
      name TEXT NOT NULL,
      size TEXT NOT NULL,
      mediaType TEXT NOT NULL,
      extension TEXT NOT NULL,
      duration TEXT NOT NULL,
      albumArt TEXT,
      mediaRoute TEXT,
      order_index INTEGER
    );
  ''');

    await db.execute('''
    CREATE INDEX idx_favorites_path
    ON favorites (path);
  ''');

    // ---------------------------------------------
    // 4) Black List
    // ---------------------------------------------
    await db.execute("""
    CREATE TABLE IF NOT EXISTS blocked_sources (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    path TEXT UNIQUE
  );
  """);

    // ---------------------------------------------
    // 5) Favorites Radio Station
    // ---------------------------------------------
    await db.execute('''
    CREATE TABLE favorite_radio_stations (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      radioStationCountry TEXT NOT NULL,
      radioStationId TEXT NOT NULL,
      radioStationName TEXT NOT NULL,
      radioStationLocation TEXT NOT NULL,
      radioStationUrl TEXT NOT NULL,
      radioStationLogo TEXT,
      radioStationStatus TEXT,
      order_index INTEGER,
      UNIQUE(radioStationName, radioStationLocation)
    );
  ''');

    // ---------------------------------------------
    // 6) Save Radio Station state
    // ---------------------------------------------
    await db.execute('''
    CREATE TABLE radio_persist_state (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      lastPlayedStationList TEXT NOT NULL,
      streamingIndex INTEGER NOT NULL,
      radioStationCountry TEXT NOT NULL
    );
  ''');

    // ---------------------------------------------
    // 7) Music Player Persist State
    // ---------------------------------------------
    await db.execute('''
    CREATE TABLE music_player_persist_state (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      
      currentLoopMode TEXT NOT NULL,
      mediaIndex INTEGER NOT NULL,
      mediaTotalDuration INTEGER NOT NULL, 
      mediaCurrentDuration INTEGER NOT NULL,
      playerSpeed REAL NOT NULL,
      persistPlaylist TEXT NOT NULL,
      playingFromPlaylist TEXT NOT NULL
    );
  ''');

    // Initial State (first time the app is open)
    await db.insert('music_player_persist_state', {
      'id': 1,
      'currentLoopMode': 'CurrentLoopMode.all',
      'mediaIndex': 0,
      'mediaTotalDuration': 0,
      'mediaCurrentDuration': 0,
      'playerSpeed': 1.0,
      'persistPlaylist': '[]',
      'playingFromPlaylist': '',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    // ---------------------------------------------
    // 8) Radio Stations Tables
    // ---------------------------------------------
    await db.execute(''' 
      CREATE TABLE radio_stations ( 
        radioStationId TEXT PRIMARY KEY, 
        radioStationCountry TEXT, 
        radioStationName TEXT, 
        radioStationLocation TEXT, 
        radioStationUrl TEXT, 
        radioStationLogo TEXT, 
        radioStationStatus TEXT 
      ) 
    ''');

    // ---------------------------------------------
    // 9) Radio Metadata
    // ---------------------------------------------
    await db.execute(''' 
      CREATE TABLE radio_metadata (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        radio_local_version INTEGER NOT NULL DEFAULT 1,
        upgrading_status TEXT NOT NULL DEFAULT 'none',
        current_manifest_branch TEXT NOT NULL DEFAULT 'main'
      ) 
    ''');

    // ---------------------------------------------
    // 10) Initial radio data
    // ---------------------------------------------
    await setupRadioTablesAndInitialData(db);
  }
}

// IMPORTANT:
// Never use or create a getFolderContentByName() because of the folders with the same name!
