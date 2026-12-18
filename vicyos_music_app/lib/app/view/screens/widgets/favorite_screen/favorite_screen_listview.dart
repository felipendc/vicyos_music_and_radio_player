import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/icons/listview_media_icon_widget.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/icons/listview_trailing_more_vert_icon_widget.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_subtitle_widget.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_title_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottomsheet_song_preview.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class FavoriteScreenListviewWidget extends StatelessWidget {
  const FavoriteScreenListviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
      stream: currentMediaNameStreamController.stream,
      builder: (context, snapshot) {
        return FutureBuilder(
          future: AppDatabase.instance.getFavorites(),
          builder: (context, snapshot) {
            final favoriteMedia = snapshot.data ?? [];

            return Expanded(
              child: ListView.builder(
                itemExtent: 67,
                padding: const EdgeInsets.only(bottom: 112),
                itemCount: favoriteMedia.length,
                itemBuilder: (context, index) {
                  final media = favoriteMedia[index];
                  return GestureDetector(
                    onLongPress: () async {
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
                            audioRoute: NavigationButtons.favorites.toString(),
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
                      title: ListviewTextTitle(title: media.name),
                      subtitle: ListviewTextSubtitle(
                        subtitle:
                            "${media.size} • ${media.extension.toUpperCase()} • ${media.duration}",
                      ),
                      trailing: ListviewTrailingMoreVertIcon(
                        media: media,
                        mediaType: MediaTypeFilter.audioAndVideo,
                        audioRoute: NavigationButtons.favorites.toString(),
                        isFromMediaScreen: false,
                        isFromPlaylistMediaScreen: false,
                        isFromFavoriteScreen: true,
                        folderMediaList: favoriteMedia,
                      ),
                      onTap: () async {
                        if (media.path == currentMediaFullPath &&
                            mediaCurrentRouteType ==
                                NavigationButtons.favorites.toString()) {
                          if (mediaIsPlaying) {
                            audioPlayer.pause();
                            mediaIsPlaying = false;
                          } else {
                            if (isRadioOn) {
                              if (streamRecorder.isRecording) {
                                streamRecorder.stopRecording();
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
                              turnOffRadioStation();
                            }

                            audioPlayer.play();
                            mediaIsPlaying = true;
                          }
                        } else {
                          setFolderAsPlaylist(
                            currentFolder: favoriteMedia,
                            currentIndex: index,
                            context: context,
                            audioRoute: NavigationButtons.favorites.toString(),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
