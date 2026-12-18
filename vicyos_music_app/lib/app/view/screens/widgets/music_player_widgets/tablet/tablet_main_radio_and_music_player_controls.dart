import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class TabletMainRadioAndMusicPlayerControls extends StatelessWidget {
  const TabletMainRadioAndMusicPlayerControls({super.key});

  @override
  Widget build(BuildContext context) {
    return isRadioOn
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: IconButton(
                  iconSize: 10,
                  onPressed: () async {
                    await radioSeekToPrevious(context);
                  },
                  icon: Image.asset(
                    "assets/img/player/previous_song.png",
                  ),
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              StreamBuilder<PlayerState>(
                stream: radioPlayer.playerStateStream,
                builder: (context, snapshot) {
                  final playerState = snapshot.data;
                  final playing = playerState?.playing;
                  if (playing != true) {
                    return SizedBox(
                      width: 82,
                      height: 82,
                      child: IconButton(
                        iconSize: 45,
                        onPressed: () {
                          radioPlayOrPause(
                            context: context,
                            radioStationCountryList:
                                currentRadioStationCountryList,
                          );
                        },
                        icon: Image.asset(
                          "assets/img/player/round-play-button_icon.png",
                        ),
                      ),
                    );
                  } else {
                    return SizedBox(
                      width: 82,
                      height: 82,
                      child: IconButton(
                        iconSize: 45,
                        onPressed: () {
                          radioPlayOrPause(
                            context: context,
                            radioStationCountryList:
                                currentRadioStationCountryList,
                          );
                        },
                        icon: Image.asset(
                          "assets/img/player/round-pause-button_icon.png",
                          color: TColor.primaryText80,
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(
                width: 10,
              ),
              SizedBox(
                width: 60,
                height: 60,
                child: IconButton(
                  onPressed: () async {
                    await radioSeekToNext(context);
                  },
                  icon: Image.asset(
                    "assets/img/player/next_song.png",
                  ),
                ),
              ),
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: IconButton(
                  iconSize: 10,
                  onPressed: () async {
                    await previousMedia();
                  },
                  icon: Image.asset(
                    "assets/img/player/previous_song.png",
                  ),
                ),
              ),
              SizedBox(
                width: 65,
                height: 65,
                child: IconButton(
                  iconSize: 10,
                  onPressed: () {
                    rewind();
                  },
                  icon: Image.asset(
                    "assets/img/player/backward-5-seconds.png",
                    color: TColor.primaryText80,
                  ),
                ),
              ),
              const SizedBox(
                width: 0,
              ),
              StreamBuilder<PlayerState>(
                stream: audioPlayer.playerStateStream,
                builder: (context, snapshot) {
                  final playerState = snapshot.data;

                  final playing = playerState?.playing;
                  if (playing != true) {
                    return SizedBox(
                      width: 82,
                      height: 82,
                      child: IconButton(
                        iconSize: 45,
                        onPressed: () async {
                          if (audioPlayer.audioSources.isNotEmpty) {
                            // Turn off the radio station before playing a local media
                            if (isRadioOn) {
                              if (streamRecorder.isRecording) {
                                streamRecorder.stopRecording();
                                showRadioPlaybackSpeedWarningSnackBar(
                                  context: context,
                                  text: AppLocalizations.of(context)!
                                      .radio_recording,
                                  message: AppLocalizations.of(context)!
                                      .radio_recording_saved_successfully,
                                );
                              }
                              await turnOffRadioStation();
                            }
                            audioPlayer.play();
                          }
                        },
                        icon: Image.asset(
                          "assets/img/player/round-play-button_icon.png",
                        ),
                      ),
                    );
                  } else {
                    return SizedBox(
                      width: 82,
                      height: 82,
                      child: IconButton(
                        iconSize: 45,
                        onPressed: () {
                          audioPlayer.pause();
                        },
                        icon: Image.asset(
                          "assets/img/player/round-pause-button_icon.png",
                          color: TColor.primaryText80,
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(
                width: 1,
              ),
              SizedBox(
                width: 65,
                height: 65,
                child: IconButton(
                  iconSize: 10,
                  onPressed: () {
                    forward();
                  },
                  icon: Image.asset(
                    "assets/img/player/forward-5-seconds.png",
                    color: TColor.primaryText80,
                  ),
                ),
              ),
              SizedBox(
                width: 60,
                height: 60,
                child: IconButton(
                  onPressed: () async {
                    await nextMedia();
                  },
                  icon: Image.asset(
                    "assets/img/player/next_song.png",
                  ),
                ),
              ),
            ],
          );
  }
}
