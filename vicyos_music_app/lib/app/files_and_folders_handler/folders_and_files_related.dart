import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:path/path.dart' as path;
import 'package:share_plus/share_plus.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/permission_handler/permission_handler.dart'
    show requestAudioPermission, isPermissionGranted;
import 'package:vicyos_music/app/services/media_fetcher.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

Future<void> checkAndroidSDKVersion() async {
  int sdkInt = 0;

  // Get Android SDK version
  final result = await Process.run('getprop', ['ro.build.version.sdk']);
  if (result.exitCode == 0) {
    sdkInt = int.tryParse(result.stdout.toString().trim()) ?? 0;
  }

  // If Android SDK version is 33 or up, the android version is 13 or up
  if (Platform.isAndroid && sdkInt >= 33) {
    isAndroid13orUp = true;
  } else {
    isAndroid13orUp = false;
  }
}

/// Function that populates the database with folders, video, and audio files
Future<void> startSyncingMediaFiles({
  required bool isFromMediaWatcherListener,
}) async {
  if (!isPermissionGranted) {
    await requestAudioPermission();
  }

  // ---------------------------
  if (isPermissionGranted) {
    rebuildHomePageFolderListNotifier(FetchingMedia.fetching);
    await MediaFetcher.syncAllMediaToDB(
      isFromMediaWatcherListener: isFromMediaWatcherListener,
    );
  }
  // ---------------------------

  // Clear playlist (audioSources) when the media files are resynced to fix player playing button
  if (audioPlayer.audioSources.isEmpty) {
    // But only clear the audioSources if the dbPersistPlaylist is empty
    // to avoid bugs
    final persistPlaylistIsEmpty = await AppDatabase.instance
        .isPlaylistStateEmpty();
    if (persistPlaylistIsEmpty) {
      await clearPlaylist();
      if (audioPlayer.playing) {
        await clearPlaylist();
      }
    }
  }

  // Remove empty folders and Deleted folders from the device music folder
  await AppDatabase.instance.cleanUpRemoveEmptyFoldersAndOldMedias();

  if (isPermissionGranted) {
    final bool hasMediaFolders =
        (await AppDatabase.instance.getAllFolderPathsFromDB()).isNotEmpty;

    final bool blocklistIsEmpty = await AppDatabase.instance.isBlocklistEmpty();

    if (hasMediaFolders) {
      // Database is not empty!
      rebuildHomePageFolderListNotifier(FetchingMedia.done);
      //
    } else if (!hasMediaFolders && !blocklistIsEmpty) {
      // Database is empty because blocklist is not empty
      rebuildHomePageFolderListNotifier(FetchingMedia.blocklistIsNotEmpty);
      //
    } else if (!hasMediaFolders && userDeviceHasNoMediaFiles) {
      // Database is empty, and user device has no media files
      rebuildHomePageFolderListNotifier(FetchingMedia.noMediaFilesFound);
      //
    } else {
      rebuildHomePageFolderListNotifier(FetchingMedia.nullValue);
    }
  } else {
    // No permission granted
    rebuildHomePageFolderListNotifier(FetchingMedia.permissionDenied);
  }

  // Rebuild the media and folders list screen
  await rebuildMediaListScreenNotifier();
  await rebuildPlaylistScreenNotifier();
  await rebuildFavoriteScreenNotifier();
}

/// Helper functions
String folderName(String folderDir) {
  File folderPath = File(folderDir);
  String name = folderPath.uri.pathSegments.last;
  return name[0].toUpperCase() + name.substring(1);
}

String mediaName(String mediaPath) {
  return path.basenameWithoutExtension(mediaPath);
}

Future<void> sharingFiles(dynamic shareFile, BuildContext context) async {
  if (shareFile is String) {
    await SharePlus.instance.share(
      ShareParams(
        text: AppLocalizations.of(context)!.single_shared_file,
        files: [XFile(shareFile)],
      ),
    );
  } else if (shareFile is Set<MediaInfo>) {
    List<XFile> files = shareFile.map((audio) => XFile(audio.path)).toList();
    await SharePlus.instance.share(
      ShareParams(
        text: AppLocalizations.of(
          context,
        )!.multiple_shared_files(shareFile.length),
        files: files,
      ),
    );
  }
}

Future<void> deleteMediaFromStorage({
  required BuildContext context,
  required String wasDeleted,
  required String mediaPath,
  bool? multipleFiles,
}) async {
  if (wasDeleted == "Files deleted successfully") {
    // Re-sync the folder list
    await startSyncingMediaFiles(isFromMediaWatcherListener: false);

    // Delete media path from DB and playlists and favorites
    await AppDatabase.instance.deleteMediaPath(mediaPath);

    rebuildMediaListScreenNotifier();
    rebuildHomePageFolderListNotifier(FetchingMedia.done);
    currentMediaNavigationRouteNotifier();

    if (multipleFiles != true || multipleFiles == null) {
      if (context.mounted) {
        Navigator.pop(context);
      }
    }

    if (context.mounted) {
      showFileDeletedMessageSnackBar(
        context,
        mediaName(mediaPath),
        AppLocalizations.of(context)!.deleted_successfully,
      );
    }
  } else if (wasDeleted != "Files deleted successfully") {
    if (multipleFiles != true || multipleFiles == null) {
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }
}

String formatFileSize(int bytes) {
  const int kb = 1024;
  const int mb = kb * 1024;
  const int gb = mb * 1024;
  const int tb = gb * 1024;

  if (bytes >= tb) {
    return "${(bytes / tb).toStringAsFixed(2)} TB";
  } else if (bytes >= gb) {
    return "${(bytes / gb).toStringAsFixed(2)} GB";
  } else if (bytes >= mb) {
    return "${(bytes / mb).toStringAsFixed(2)} MB";
  } else if (bytes >= kb) {
    return "${(bytes / kb).toStringAsFixed(2)} KB";
  } else {
    return "$bytes B";
  }
}
