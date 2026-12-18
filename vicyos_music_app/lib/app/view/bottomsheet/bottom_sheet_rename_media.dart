import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/permission_handler/permission_handler.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/services/media_rename_channel.dart';
import 'package:vicyos_music/app/view/screens/search_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RenameMediaBottomSheet extends StatelessWidget {
  final MediaInfo mediaModel;

  const RenameMediaBottomSheet({required this.mediaModel, super.key});

  @override
  Widget build(BuildContext context) {
    setScreenOrientation();

    TextEditingController renameMediaController = TextEditingController();

    renameMediaController.text = mediaModel.name;
    renameMediaController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: mediaModel.name.length,
    );

    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.only(
        bottom: bottomNavbarHeight + 20,
        left: 10,
        right: 10,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
          bottom: Radius.circular(25),
        ),
        child: Container(
          color: TColor.bg,
          height: 228, // Adjust the height as needed
          padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Container(
                  decoration: BoxDecoration(
                    // color: Colors.grey,
                    color: Color(0xff181B2C),
                  ),
                  height: 73, // Loading enabled
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 8, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (mediaModel.mediaType == "video")
                                        ? AppLocalizations.of(
                                            context,
                                          )!.rename_video_elipsis
                                        : AppLocalizations.of(
                                            context,
                                          )!.rename_song_elipsis,
                                    style: TextStyle(
                                      color: TColor.primaryText28.withValues(
                                        alpha: 0.84,
                                      ),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.2,
                                          ),
                                          offset: Offset(1, 1),
                                          blurRadius: 3,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 30,
                                    width: 270,
                                    // color: Colors.grey,
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.choose_a_new_name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: TColor.primaryText.withValues(
                                          alpha: 0.84,
                                        ),
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        shadows: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.2,
                                            ),
                                            spreadRadius: 5,
                                            blurRadius: 8,
                                            offset: Offset(2, 4),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Material(
                                    color: Colors.transparent,
                                    child: SizedBox(
                                      width: 35,
                                      height: 35,
                                      child: IconButton(
                                        splashRadius: 20,
                                        iconSize: 10,
                                        onPressed: () async {
                                          Navigator.pop(context, "");
                                          hideMiniPlayerNotifier(false);
                                        },
                                        icon: Image.asset(
                                          "assets/img/menu/close.png",
                                          color: TColor.lightGray,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Expanded(
                child: Column(
                  children: [
                    Container(
                      color: TColor.bg,
                      child: Padding(
                        padding: EdgeInsetsGeometry.only(left: 18, right: 18),
                        child: TextField(
                          autofocus: true,
                          textCapitalization: TextCapitalization.sentences,
                          controller: renameMediaController,
                          decoration: InputDecoration(
                            hintStyle: const TextStyle(color: Colors.white60),
                            labelStyle: const TextStyle(color: Colors.white70),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide(
                                color: TColor.focusSecondary.withValues(
                                  alpha: 80,
                                ),
                                width: 3,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide(
                                color: TColor.focusSecondary.withValues(
                                  alpha: 80,
                                ),
                                width: 3,
                              ),
                            ),
                          ),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          child: Text(
                            AppLocalizations.of(context)!.cancel,

                            style: TextStyle(fontSize: 16),
                          ),
                          onPressed: () {
                            Navigator.pop(context, "");
                          },
                        ),
                        TextButton(
                          child: Text(
                            AppLocalizations.of(context)!.rename,
                            style: TextStyle(fontSize: 16),
                          ),
                          onPressed: () async {
                            await requestAudioPermission();

                            final String oldPath = mediaModel.path;
                            final String newName = renameMediaController.text;
                            final String newPath = buildNewMediaPath(
                              oldPath: oldPath,
                              newName: newName,
                            );

                            final nameAlreadyExists = File(
                              newPath,
                            ).existsSync();

                            if (nameAlreadyExists) {
                              if (context.mounted) {
                                renamePlaylistSnackBar(
                                  context: context,
                                  text: AppLocalizations.of(
                                    context,
                                  )!.this_name_has_already_been_used,
                                  message: AppLocalizations.of(
                                    context,
                                  )!.please_try_another_one,
                                );
                              }
                            } else {
                              final bool mediaRenamed =
                                  await renameMediaAndResyncDatabase(
                                    oldPath: oldPath,
                                    newPath: newPath,
                                    newName: newName,
                                  );

                              if (mediaRenamed) {
                                if (context.mounted) {
                                  renamePlaylistSnackBar(
                                    context: context,
                                    text: newName,
                                    message: (mediaModel.mediaType == "video")
                                        ? AppLocalizations.of(
                                            context,
                                          )!.video_renamed_successfully
                                        : AppLocalizations.of(
                                            context,
                                          )!.song_renamed_successfully,
                                  );
                                }
                              } else {
                                if (context.mounted) {
                                  renamePlaylistSnackBar(
                                    context: context,
                                    text: AppLocalizations.of(
                                      context,
                                    )!.failed_to_rename,
                                    message: (mediaModel.mediaType == "video")
                                        ? AppLocalizations.of(
                                            context,
                                          )!.unable_to_rename_video
                                        : AppLocalizations.of(
                                            context,
                                          )!.unable_to_rename_song,
                                  );
                                }
                              }
                              // Close bottom sheet
                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            }
                          },
                        ),
                        SizedBox(width: 15),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> renameMediaAndResyncDatabase({
  required String oldPath,
  required String newPath,
  required String newName,
}) async {
  final bool mediaExists = File(oldPath).existsSync();

  if (isPermissionGranted) {
    // Check if the media exists in the user's device
    if (mediaExists) {
      await requestAudioPermission();

      final bool mediaWasRenamed = await FileRenamerChannel.renameFile(
        oldPath: oldPath,
        newName: newName,
      );

      // If the mediaFile was renamed successfully....
      // Replace the media in playing queue, favorites, playlists,
      if (mediaWasRenamed) {
        // Check if the foundMedia list from media search screen, contains old path
        // if so, replace it with the new path
        replaceAudioInfoPath(
          audioList: searchMediaFromDataBase,
          oldPath: oldPath,
          newPath: newPath,
          newName: newName,
        );

        // Check if old media is in the playing queue, if so, replace it
        await renameMediaInPlayingQueue(oldPath: oldPath, newPath: newPath);

        // Replace the media path in playlists, favorites, and music_folders
        await AppDatabase.instance
            .replaceMediaPathFromFavoritesPlaylistsMusicFolders(
              oldPath: oldPath,
              newPath: newPath,
              newName: newName,
            );

        return true;
      } else {
        //
        return false;
      }
    } else {
      return false;
    }
  } else {
    return false;
  }
}

/// Replace a file in the player's playlist by its path (new just_audio API)
Future<void> renameMediaInPlayingQueue({
  required String oldPath,
  required String newPath,
}) async {
  final newMediaName = mediaName(newPath);
  final playlist = audioPlayer.sequence;

  if (playlist.isEmpty) return;

  int indexToReplace = -1;
  MediaItem? oldMediaItem;

  // 1️⃣ Find the AudioSource by file path
  for (int i = 0; i < playlist.length; i++) {
    final source = playlist[i];

    if (source is ProgressiveAudioSource) {
      if (source.uri.toFilePath() == oldPath) {
        indexToReplace = i;
        if (source.tag is MediaItem) {
          oldMediaItem = source.tag as MediaItem;
        }
        break;
      }
    }
  }

  if (indexToReplace == -1) return; // file not found

  // 2️⃣ Create a new MediaItem keeping old metadata
  final newMediaItem = (oldMediaItem != null)
      ? oldMediaItem.copyWith(
          id: newPath,
          title: newMediaName,
          artUri: oldMediaItem.artUri,
          extras: oldMediaItem.extras,
        )
      : MediaItem(id: newPath, title: newPath.split('/').last);

  // 3️⃣ Create new AudioSource with new path and tag
  final newSource = AudioSource.uri(Uri.file(newPath), tag: newMediaItem);

  // 4️⃣ Replace in the sequence
  final newSources = List<AudioSource>.from(playlist);
  newSources[indexToReplace] = newSource;

  // 5️⃣ Update the player with the new list while keeping current playback
  await audioPlayer.setAudioSources(
    newSources,
    initialIndex: audioPlayer.currentIndex ?? 0,
    initialPosition: audioPlayer.position,
  );

  final bool isNewPathPlaying = (audioPlayer.currentIndex == indexToReplace);
  if (isNewPathPlaying) {
    currentMediaName = newMediaName;
    currentMediaNameNotifier();
  }
}

String buildNewMediaPath({required String oldPath, required String newName}) {
  // Extract the directory of the file
  final String folder = p.dirname(oldPath);

  // Extract the file extension (e.g., ".mp3")
  final String extension = p.extension(oldPath);

  // Build the new full path using the same folder and extension
  final String newPath = p.join(folder, "$newName$extension");
  return newPath;
}

/// Replace an old path with a new path inside a list of AudioInfo
void replaceAudioInfoPath({
  required List<MediaInfo> audioList,
  required String oldPath,
  required String newPath,
  required String newName,
}) {
  for (int i = 0; i < audioList.length; i++) {
    if (audioList[i].path == oldPath) {
      isSearchingMediaNotifier(Searching.searching);
      // Replace only the path, keep other fields the same
      audioList[i] = audioList[i].copyWith(path: newPath, name: newName);

      isSearchingMediaNotifier(Searching.finished);
    }
  }
}
