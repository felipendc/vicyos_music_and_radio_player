import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/marquee_text_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/navigation_animation/main_player_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/view/screens/main_player_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class BottomMusicPlayer extends StatelessWidget {
  const BottomMusicPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.sizeOf(context);

    return Stack(
      children: [
        Container(
          width: media.width * 0.94,
          margin: const EdgeInsets.only(top: 0, bottom: 18),
          height: 72,
          decoration: BoxDecoration(
            color: Color(0xff2A2D40),
            boxShadow: [
              BoxShadow(
                color: Color(0xff000000).withValues(alpha: 0.5),
                spreadRadius: 0.4,
                blurRadius: 12,
                offset: Offset(1, 1),
              ),
            ],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 5, 10, 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 1, 7, 0),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  media.width * 0.7,
                                ),
                                child: StreamBuilder<void>(
                                  stream: null,
                                  builder: (context, snapshot) {
                                    return Image.asset(
                                      "assets/img/default_album_art/lofi-woman-album-cover-art_10.png",
                                      width: media.width * 0.15,
                                      height: media.width * 0.15,
                                      fit: BoxFit.cover,
                                    );
                                  },
                                ),
                              ),
                              StreamBuilder<void>(
                                stream:
                                    currentMediaDurationPositionStreamController
                                        .stream,
                                builder: (context, snapshot) {
                                  return SizedBox(
                                    width: media.width * 0.15,
                                    height: media.width * 0.15,
                                    child: SleekCircularSlider(
                                      appearance: CircularSliderAppearance(
                                        customWidths: CustomSliderWidths(
                                          trackWidth: 3.5,
                                          progressBarWidth: 3.5,
                                          shadowWidth: 10,
                                        ),
                                        customColors: CustomSliderColors(
                                          dotColor: const Color(0xffFFB1B2),
                                          trackColor: const Color(
                                            0xffffffff,
                                          ).withValues(alpha: 0.3),
                                          progressBarColors: [
                                            TColor.focusStart,
                                            TColor.focusStart,
                                          ],
                                          shadowColor: const Color(0xffFFB1B2),
                                          shadowMaxOpacity: 0.05,
                                        ),
                                        infoProperties: InfoProperties(
                                          topLabelStyle: const TextStyle(
                                            color: Colors.transparent,
                                            fontSize: 0,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          topLabelText: 'Elapsed',
                                          bottomLabelStyle: const TextStyle(
                                            color: Colors.transparent,
                                            fontSize: 0,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          bottomLabelText: 'time',
                                          mainLabelStyle: const TextStyle(
                                            color: Colors.transparent,
                                            fontSize: 00,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        startAngle: 270,
                                        angleRange: 360,
                                        size: 350.0,
                                      ),
                                      min: 0,
                                      max:
                                          !sleekCircularSliderDuration
                                                  .isFinite ||
                                              sleekCircularSliderDuration <= 0
                                          ? 1.0
                                          : sleekCircularSliderDuration,

                                      // The initValue.
                                      initialValue:
                                          sleekCircularSliderPosition.isFinite
                                          ? sleekCircularSliderPosition.clamp(
                                              0.0,
                                              sleekCircularSliderDuration <= 0
                                                  ? 1.0
                                                  : sleekCircularSliderDuration,
                                            )
                                          : 0.0,

                                      onChange: (value) {
                                        if (value < 0) {
                                          return;
                                        } else {
                                          audioPlayer.seek(
                                            Duration(seconds: value.toInt()),
                                          );
                                        }
                                      },

                                      onChangeEnd: (value) async {
                                        // Update the media current duration state when the player is playing
                                        await AppDatabase.instance
                                            .saveMediaCurrentDurationState(
                                              currentDuration:
                                                  currentMediaDurationPosition
                                                      .inSeconds,
                                            );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    mainPlayerIsOpen = true;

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
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        // width: media.width * 0.35,
                                        height: media.width * 0.06,
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            // Gets the width of Expanded
                                            final double width =
                                                constraints.maxWidth;
                                            return StreamBuilder<void>(
                                              stream:
                                                  currentMediaNameStreamController
                                                      .stream,
                                              builder: (context, snapshot) {
                                                return MarqueeText(
                                                  centerText: false,
                                                  // Forces rebuild when media changes
                                                  key: ValueKey(
                                                    currentMediaName,
                                                  ),
                                                  // Set dynamically based on layout
                                                  maxWidth: width,
                                                  text:
                                                      audioPlayer
                                                          .audioSources
                                                          .isEmpty
                                                      ? AppLocalizations.of(
                                                          context,
                                                        )!.the_queue_is_empty
                                                      : currentMediaName,

                                                  style: TextStyle(
                                                    color: TColor.primaryText
                                                        .withValues(
                                                          alpha: 0.84,
                                                        ),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          StreamBuilder<void>(
                                            stream:
                                                currentMediaNameStreamController
                                                    .stream,
                                            builder: (context, snapshot) {
                                              return Text(
                                                (audioPlayer
                                                        .audioSources
                                                        .isEmpty)
                                                    ? '0'
                                                    : '${currentIndex + 1}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.start,
                                                style: TextStyle(
                                                  color: TColor.secondaryText,
                                                  fontSize: 15,
                                                ),
                                              );
                                            },
                                          ),
                                          Expanded(
                                            child: StreamBuilder<void>(
                                              stream:
                                                  rebuildPlaybackQueueLengthController
                                                      .stream,
                                              builder: (context, snapshot) {
                                                return Text(
                                                  " ${AppLocalizations.of(context)!.prepositionOf} $playbackQueueLength",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.start,
                                                  style: TextStyle(
                                                    color: TColor.secondaryText,
                                                    fontSize: 15,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Row for the media controls
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          splashRadius: 20,
                          iconSize: 10,
                          onPressed: () async {
                            await previousMedia();
                          },
                          icon: Image.asset(
                            "assets/img/bottom_player/skip_previous.png",
                            color: TColor.lightGray,
                          ),
                        ),
                      ),
                      StreamBuilder<PlayerState>(
                        stream: audioPlayer.playerStateStream,
                        builder: (context, snapshot) {
                          final playerState = snapshot.data;
                          final playing = playerState?.playing;
                          if (playing != true) {
                            return SizedBox(
                              width: 45,
                              height: 45,
                              child: IconButton(
                                splashRadius: 20,
                                onPressed: () async {
                                  if (audioPlayer.audioSources.isNotEmpty) {
                                    // Turn off the radio station before playing a local media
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
                                      await turnOffRadioStation();
                                    }

                                    await audioPlayer.play();
                                  }
                                },
                                icon: Image.asset(
                                  "assets/img/bottom_player/motion_play.png",
                                  color: TColor.lightGray,
                                ),
                              ),
                            );
                          } else {
                            return SizedBox(
                              width: 45,
                              height: 45,
                              child: IconButton(
                                splashRadius: 20,
                                onPressed: () {
                                  audioPlayer.pause();
                                },
                                icon: Image.asset(
                                  "assets/img/bottom_player/motion_paused.png",
                                  color: TColor.lightGray,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: IconButton(
                          iconSize: 10,
                          splashRadius: 20,
                          onPressed: () async {
                            await nextMedia();
                          },
                          icon: Image.asset(
                            "assets/img/bottom_player/skip_next.png",
                            color: TColor.lightGray,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
