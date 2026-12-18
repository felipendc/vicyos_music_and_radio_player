import 'package:flutter/services.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/models/folder_sources.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/permission_handler/permission_handler.dart';
import 'package:vicyos_music/database/database.dart';

class MediaFetcher {
  static const MethodChannel _channel = MethodChannel("media.query.channel");

  // Fetches audio and video from Android and converts them into List<AudioInfo>
  static Future<List<MediaInfo>> fetchMedia() async {
    // Fetch native media
    final rawList = await _channel.invokeMethod("getAudiosAndVideos");

    final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
      rawList.map((e) => Map<String, dynamic>.from(e)),
    );

    final List<MediaInfo> mediaList = [];

    final blocklistIsEmpty = await AppDatabase.instance.isBlocklistEmpty();

    for (final item in data) {
      final path = item["path"] as String;

      if (!blocklistIsEmpty) {
        // Apply blacklist
        if (await AppDatabase.instance.isBlockedPath(path)) continue;
      }

      final sizeBytes = item["sizeBytes"] as int;
      final mime = item["mime"] as String?;
      final durationMs = item["durationMs"];
      final albumArt = item["albumArt"];

      final extension = path.split(".").last.toLowerCase();
      final mediaType = mime?.startsWith("audio") == true ? "audio" : "video";
      final sizeMB = formatFileSize(sizeBytes);
      final duration = formatMediaDuration(durationMs);
      final nameWithoutExtension = mediaName(path);

      mediaList.add(
        MediaInfo(
          path: path,
          name: nameWithoutExtension,
          size: sizeMB,
          extension: extension,
          mediaType: mediaType,
          duration: duration,
          albumArt: albumArt,
        ),
      );
    }

    return mediaList;
  }

  // Fetches audio and video from Android from an M3u list and converts them into List<AudioInfo>
  static Future<List<MediaInfo>> fetchMediaFromM3u({
    required List<String> importedPaths,
  }) async {
    // Fetch native media
    final rawList = await _channel.invokeMethod<List<dynamic>>(
      'getAudiosAndVideosFromM3uList',
      {'paths': importedPaths},
    );

    final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(
      (rawList ?? []).map((e) => Map<String, dynamic>.from(e)),
    );

    final List<MediaInfo> mediaList = [];

    final blocklistIsEmpty = await AppDatabase.instance.isBlocklistEmpty();

    for (final item in data) {
      final path = item["path"] as String;

      if (!blocklistIsEmpty) {
        // Apply blacklist
        if (await AppDatabase.instance.isBlockedPath(path)) continue;
      }

      final sizeBytes = item["sizeBytes"] as int;
      final mime = item["mime"] as String?;
      final durationMs = item["durationMs"];
      final albumArt = item["albumArt"];

      final extension = path.split(".").last.toLowerCase();
      final mediaType = mime?.startsWith("audio") == true ? "audio" : "video";
      final sizeMB = formatFileSize(sizeBytes);
      final duration = formatMediaDuration(durationMs);
      final nameWithoutExtension = mediaName(path);

      mediaList.add(
        MediaInfo(
          path: path,
          name: nameWithoutExtension,
          size: sizeMB,
          extension: extension,
          mediaType: mediaType,
          duration: duration,
          albumArt: albumArt,
        ),
      );
    }

    return mediaList;
  }

  /// Organizes music by folder and saves it to the database
  static Future<void> syncAllMediaToDB({
    required bool isFromMediaWatcherListener,
  }) async {
    // All the Audios and videos fetched from the user's device via Platform Channel
    final mediaList = await fetchMedia();

    // Check if the user's device has media files
    if (mediaList.isEmpty) {
      if (isPermissionGranted) {
        userDeviceHasNoMediaFiles = true;
        return;
      }
    } else {
      userDeviceHasNoMediaFiles = false;
    }

    // 1. Create map <folderPath, List<AudioInfo>>
    final Map<String, List<MediaInfo>> folderMap = {};

    for (final media in mediaList) {
      final folderPath = media.path.substring(0, media.path.lastIndexOf('/'));

      folderMap.putIfAbsent(folderPath, () => []).add(media);
    }

    // 2. Iterate through folders and save in DB
    for (final entry in folderMap.entries) {
      final name = folderName(entry.key);
      final folderPath = '${entry.key}/';

      final folderMediaList = entry.value;

      int audioCount = 0;
      int videoCount = 0;

      // 2️ Count files by type
      for (final media in folderMediaList) {
        final type = media.mediaType.toLowerCase();
        if (type == 'audio') audioCount++;
        if (type == 'video') videoCount++;
      }

      // 3️ Define enum according to detected types
      MediaTypeFilter mediaTypeFilter;

      if (audioCount > 0 && videoCount == 0) {
        mediaTypeFilter = MediaTypeFilter.audioOnly;
      } else if (audioCount == 0 && videoCount > 0) {
        mediaTypeFilter = MediaTypeFilter.videoOnly;
      } else if (audioCount > 0 && videoCount > 0) {
        mediaTypeFilter = MediaTypeFilter.audioAndVideo;
      } else {
        mediaTypeFilter = MediaTypeFilter.none; // empty folder
      }

      // Save in DB
      await AppDatabase.instance.syncFolder(
        folder: FolderSources(
          folderName: name,
          folderPath: folderPath,
          folderSongCount: audioCount,
          folderVideoCount: videoCount,
          mediaPathList: folderMediaList,
          mediaTypeFilter: mediaTypeFilter.toString(),
        ),
        isFromMediaWatcherListener: isFromMediaWatcherListener,
      );
    }

    rebuildHomePageFolderListNotifier(FetchingMedia.done);
  }
}
