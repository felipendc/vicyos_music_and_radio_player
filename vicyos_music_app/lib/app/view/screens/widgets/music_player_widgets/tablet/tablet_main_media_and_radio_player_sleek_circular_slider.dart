import 'package:material_ui/material_ui.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:wave_progress_widget/wave_progress.dart';

class TabletMainMediaAndRadioPlayerSleekCircularSlider extends StatelessWidget {
  final Size media;
  const TabletMainMediaAndRadioPlayerSleekCircularSlider({
    super.key,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(media.width * 0.185),
          child: StreamBuilder<void>(
            stream: null,
            builder: (context, snapshot) {
              return Image.asset(
                "assets/img/default_album_art/lofi-woman-album-cover-art_10.png",
                width: media.width * 0.185,
                height: media.width * 0.185,
                fit: BoxFit.cover,
              );
            },
          ),
        ),
        WaveProgress(
          size: MediaQuery.of(context).size.width * 0.184,
          borderColor: Colors.transparent,
          fillColor: Colors.blueAccent,
          progress: 10.0,
        ),
        SizedBox(
          width: media.width * 0.185,
          height: media.width * 0.185,
          child: isRadioOn
              ? SleekCircularSlider(
                  appearance: CircularSliderAppearance(
                    customWidths: CustomSliderWidths(
                      trackWidth: 4,
                      progressBarWidth: 6,
                      shadowWidth: 30,
                    ),
                    customColors: CustomSliderColors(
                      dotColor: const Color(0xffFFB1B2),
                      trackColor: const Color(
                        0xffffffff,
                      ).withValues(alpha: 0.3),
                      progressBarColors: [
                        const Color(0xffFB9967),
                        const Color(0xffE9585A),
                      ],
                      shadowColor: const Color(0xffFFB1B2),
                      shadowMaxOpacity: 0.05,
                    ),
                    infoProperties: InfoProperties(
                      topLabelStyle: const TextStyle(
                        color: Colors.transparent,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                      topLabelText: 'Elapsed',
                      bottomLabelStyle: const TextStyle(
                        color: Colors.transparent,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                      bottomLabelText: 'time',
                      mainLabelStyle: const TextStyle(
                        color: Colors.transparent,
                        fontSize: 50.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    startAngle: 270,
                    angleRange: 360,
                    size: 350.0,
                  ),
                  min: 0,
                  max: 1,

                  // The initValue has been renamed to value.
                  initialValue: 0,
                )
              : StreamBuilder<void>(
                  stream: clearPlaybackQueueStreamController.stream,
                  builder: (context, snapshot) {
                    return StreamBuilder<void>(
                      stream:
                          currentMediaDurationPositionStreamController.stream,
                      builder: (context, snapshot) {
                        if (audioPlayer.audioSources.isEmpty) {
                          sleekCircularSliderPosition = Duration.zero.inSeconds
                              .toDouble();
                        }
                        return SleekCircularSlider(
                          appearance: CircularSliderAppearance(
                            customWidths: CustomSliderWidths(
                              trackWidth: 4,
                              progressBarWidth: 6,
                              shadowWidth: 30,
                            ),
                            customColors: CustomSliderColors(
                              dotColor: const Color(0xffFFB1B2),
                              trackColor: const Color(
                                0xffffffff,
                              ).withValues(alpha: 0.3),
                              progressBarColors: [
                                const Color(0xffFB9967),
                                const Color(0xffE9585A),
                              ],
                              shadowColor: const Color(0xffFFB1B2),
                              shadowMaxOpacity: 0.05,
                            ),
                            infoProperties: InfoProperties(
                              topLabelStyle: const TextStyle(
                                color: Colors.transparent,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                              topLabelText: 'Elapsed',
                              bottomLabelStyle: const TextStyle(
                                color: Colors.transparent,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                              bottomLabelText: 'time',
                              mainLabelStyle: const TextStyle(
                                color: Colors.transparent,
                                fontSize: 50.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            startAngle: 270,
                            angleRange: 360,
                            size: 350.0,
                          ),
                          min: 0,
                          max:
                              !sleekCircularSliderDuration.isFinite ||
                                  sleekCircularSliderDuration <= 0
                              ? 1.0
                              : sleekCircularSliderDuration,

                          // The initValue has been renamed to value.
                          initialValue: sleekCircularSliderPosition.isFinite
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
                                      currentMediaDurationPosition.inSeconds,
                                );
                          },
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
