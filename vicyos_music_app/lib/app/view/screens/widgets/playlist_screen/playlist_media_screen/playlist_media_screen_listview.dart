import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/icons/listview_media_icon_widget.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/icons/listview_trailing_favorites_toggle.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_song_info_more.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottomsheet_song_preview.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class PlaylistMediaScreenListview extends StatelessWidget {
  final int playlistModelIndex;

  const PlaylistMediaScreenListview({
    super.key,
    required this.playlistModelIndex,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
      stream: currentMediaNameStreamController.stream,
      builder: (context, snapshot) {
        return FutureBuilder(
          future: AppDatabase.instance.getAllPlaylists(),
          builder: (context, musicSnapshot) {
            if (!musicSnapshot.hasData) {
              return const SizedBox();
            }

            final playlists = musicSnapshot.data!;

            // Avoid pixels out of range crash
            if (playlists.isEmpty || playlistModelIndex >= playlists.length) {
              return const SizedBox();
            }

            final playlistIndex = playlists[playlistModelIndex];

            return ListView.builder(
              itemExtent: 67,
              padding: const EdgeInsets.only(bottom: 112),
              itemCount: playlistIndex.playlistMedia.length,
              itemBuilder: (context, index) {
                final media = playlistIndex.playlistMedia[index];
                return GestureDetector(
                  onLongPress: () {
                    if (audioPlayer.playerState.playing) {
                      audioPlayerWasPlaying = true;
                    } else {
                      audioPlayerWasPlaying = false;
                    }

                    isMediaPreviewBottomSheetOpen = true;

                    hideMiniPlayerNotifier(true);

                    showModalBottomSheet<void>(
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      context: context,
                      builder: (BuildContext context) {
                        return MediaPreviewBottomSheet(
                          mediaModel: media,
                          audioRoute: NavigationButtons.playlists.toString(),
                          mediaType: media.mediaType,
                        );
                      },
                    ).whenComplete(() {
                      isMediaPreviewBottomSheetOpen = false;

                      // "When the bottom sheet is closed, send a signal to show the mini player again."
                      hideMiniPlayerNotifier(false);

                      audioPlayerPreview.stop();
                      audioPlayerPreview.release();

                      if (audioPlayerWasPlaying) {
                        Future.microtask(() async {
                          // Play media if radio station is turned off
                          if (!isRadioOn) {
                            await audioPlayer.play();
                          }
                        });
                      }

                      if (isRadioOn && isRadioPaused) {
                        radioPlayer.play();
                      }

                      Future.microtask(() async {
                        if (playAfterClosingPlayersPreview) {
                          // Play media if radio station is turned off
                          if (!isRadioOn) {
                            await audioPlayer.play();
                          }
                          playAfterClosingPlayersPreview = false;
                        }
                      });
                    });
                  },
                  child: ListTile(
                    key: ValueKey(media.path),
                    leading: ListviewMediaIcon(media: media),
                    title: Text(
                      media.name,
                      textAlign: TextAlign.start,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: TColor.lightGray,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      "${media.size} • ${media.extension.toUpperCase()} • ${media.duration}",
                      textAlign: TextAlign.start,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: TColor.secondaryText,
                        fontSize: 15,
                      ),
                    ),
                    trailing: Row(
                      // As I'm adding a row in the listview trailing, I need to set the mainAxisSize to minimum
                      // to avoid errors by breaking the layout.
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        ListviewFavoriteMediaToggle(mediaPath: media.path),
                        IconButton(
                          splashRadius: 24,
                          iconSize: 20,
                          icon: Image.asset(
                            "assets/img/menu/more_vert.png",
                            color: TColor.lightGray,
                          ),
                          onPressed: () async {
                            // Load updated playlists directly from database.
                            final playlistModel = await AppDatabase.instance
                                .getAllPlaylists();

                            if (playlist.isEmpty ||
                                playlistModelIndex >= playlist.length) {
                              return;
                            }

                            final mediaIsFavorite = await AppDatabase.instance
                                .isFavorite(media.path);

                            hideMiniPlayerNotifier(true);

                            if (context.mounted) {
                              final result =
                                  await showModalBottomSheet<String>(
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    context: context,
                                    builder: (BuildContext context) {
                                      return MediaInfoMoreBottomSheet(
                                        playlistModelPositionIndex:
                                            playlistModelIndex,
                                        playlistModel: playlistModel,
                                        isFromMediaScreen: false,
                                        mediaIsFavorite: mediaIsFavorite,
                                        listOfMediaModel:
                                            playlistModel[playlistModelIndex]
                                                .playlistMedia,
                                        playListName:
                                            playlistModel[playlistModelIndex]
                                                .playlistName,
                                        playlistMediaIndex: index,
                                        mediaModel: media,
                                        isFromFavoriteScreen: false,
                                        audioRoute: NavigationButtons.playlists
                                            .toString(),
                                        isFromPlaylistMediaScreen: true,
                                      );
                                    },
                                  ).whenComplete(() {
                                    if (context.mounted) {
                                      if (!Navigator.canPop(context)) {
                                      } else {
                                        hideMiniPlayerNotifier(false);
                                      }
                                    }
                                  });
                              if (result == "hide_bottom_player") {
                                hideMiniPlayerNotifier(true);
                              } else {
                                hideMiniPlayerNotifier(false);
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () async {
                      // Load updated playlists directly from database.
                      final playlistModel = await AppDatabase.instance
                          .getAllPlaylists();

                      // if (!context.mounted) return;

                      if (playlist.isEmpty ||
                          playlistModelIndex >= playlist.length) {
                        return;
                      }

                      if (media.path == currentMediaFullPath &&
                          mediaCurrentRouteType ==
                              NavigationButtons.playlists.toString()) {
                        if (mediaIsPlaying) {
                          audioPlayer.pause();
                          mediaIsPlaying = false;
                        } else {
                          if (isRadioOn) {
                            if (streamRecorder.isRecording) {
                              streamRecorder.stopRecording();
                              if (context.mounted) {
                                showRadioPlaybackSpeedWarningSnackBar(
                                  context: context,
                                  text: AppLocalizations.of(
                                    context,
                                  )!.radio_recording,
                                  message: AppLocalizations.of(
                                    context,
                                  )!.radio_recording_saved_successfully,
                                );
                              }
                            }
                            turnOffRadioStation();
                          }

                          audioPlayer.play();
                          mediaIsPlaying = true;
                        }
                      } else {
                        if (context.mounted) {
                          setFolderAsPlaylist(
                            playlistName:
                                playlistModel[playlistModelIndex].playlistName,
                            currentFolder: playlistIndex.playlistMedia,
                            currentIndex: index,
                            context: context,
                            audioRoute: NavigationButtons.playlists.toString(),
                          );
                        }
                      }
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
