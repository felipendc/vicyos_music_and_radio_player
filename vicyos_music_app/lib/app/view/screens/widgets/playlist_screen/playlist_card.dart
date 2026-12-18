import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/navigation_animation/main_player_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/main_player_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class PlaylistCard extends StatelessWidget {
  final List<Playlists> playlistModel;
  final int index;

  const PlaylistCard(
      {super.key, required this.playlistModel, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xff272A3E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),

          // subtle top highlight
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Play button
          Positioned(
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                splashColor: Colors.white24,
                highlightColor: Colors.white10,
                onTap: () async {
                  if (playingFromPlaylist ==
                      playlistModel[index].playlistName) {
                    if (mediaIsPlaying) {
                      audioPlayer.pause();
                      mediaIsPlaying = false;
                    } else {
                      if (isRadioOn) {
                        if (streamRecorder.isRecording) {
                          streamRecorder.stopRecording();
                          showRadioPlaybackSpeedWarningSnackBar(
                            context: context,
                            text: AppLocalizations.of(context)!.radio_recording,
                            message: AppLocalizations.of(context)!
                                .radio_recording_saved_successfully,
                          );
                        }
                        turnOffRadioStation();
                      }

                      audioPlayer.play();
                      mediaIsPlaying = true;
                    }
                  } else {
                    if (playlistModel[index].playlistMedia.isNotEmpty) {
                      if (deviceTypeIsSmartphone()) {
                        mainPlayerIsOpen = true;
                        hideMiniPlayerNotifier(true);
                      }

                      setFolderAsPlaylist(
                        playlistName: playlistModel[index].playlistName,
                        currentFolder: playlistModel[index].playlistMedia,
                        currentIndex: 0,
                        context: context,
                        audioRoute: NavigationButtons.playlists.toString(),
                      );

                      if (deviceType == DeviceType.smartphone) {
                        if (context.mounted) {
                          Navigator.push(
                            context,
                            mainPlayerSlideUpDownTransition(
                              MainPlayerView(),
                            ),
                          ).whenComplete(() {
                            if (mainPlayerIsOpen) {
                              mainPlayerIsOpen = false;
                            }
                            hideMiniPlayerNotifier(false);
                          });
                        }
                      }
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white10,
                    shape: BoxShape.circle,
                  ),
                  child: (playingFromPlaylist ==
                              playlistModel[index].playlistName &&
                          playlistModel[index].playlistMedia.isNotEmpty)
                      ? StreamBuilder<PlayerState>(
                          stream: audioPlayer.playerStateStream,
                          builder: (context, snapshot) {
                            final playerState = snapshot.data;

                            final playing = playerState?.playing;
                            if (playing != true) {
                              return const Icon(
                                Icons.play_arrow,
                                size: 20,
                                color: Colors.white70,
                              );
                            } else {
                              return const Icon(
                                Icons.pause,
                                size: 20,
                                color: Colors.white70,
                              );
                            }
                          },
                        )
                      : const Icon(
                          Icons.play_arrow,
                          size: 20,
                          color: Colors.white70,
                        ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),

              // Image
              Expanded(
                child: Center(
                  child: Image.asset(
                    "assets/img/playlist/playlist_flaticon.png",
                    height: 90,
                    fit: BoxFit.contain,
                    // color: TColor.focus,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Playlist Name
              Text(
                playlistModel[index].playlistName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: TColor.lightGray,
                ),
              ),

              const SizedBox(height: 0),

              // Playlist total of media
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        playlistModel[index].playlistMedia.length.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        AppLocalizations.of(context)!.playlist_total_of_songs(
                            playlistModel[index].playlistMedia.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
