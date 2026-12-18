import 'package:audioplayers/audioplayers.dart' as audio_players;
import 'package:material_ui/material_ui.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/bottom_sheet_and_players_appbars_widget.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/marquee_text_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';
import 'package:wave_progress_widget/wave_progress.dart';

class MediaPreviewBottomSheet extends StatelessWidget {
  final MediaInfo mediaModel;
  final String audioRoute;
  final String mediaType;

  const MediaPreviewBottomSheet({
    super.key,
    required this.mediaModel,
    required this.audioRoute,
    required this.mediaType,
  });

  @override
  Widget build(BuildContext context) {
    previewMedia(mediaModel.path);
    var media = MediaQuery.of(context).size;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(25),
        bottom: Radius.circular(0),
      ),
      child: Container(
        color: TColor.bg,
        height: deviceTypeIsTablet()
            ? media.height * 0.76
            : media.height * 0.62, // Adjust the height
        child: Scaffold(
          appBar: previewPlayerViewAppBar(
            context: context,
            filePath: mediaModel.path,
            audioRoute: audioRoute,
            mediaType: mediaType,
          ),
          body: Container(
            color: TColor.bg,
            // height:  media.height * 0.5, // Adjust the height
            padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          deviceTypeIsTablet()
                              ? media.width * 0.2
                              : media.width * 0.5,
                        ),
                        child: StreamBuilder<void>(
                          stream: null,
                          builder: (context, snapshot) {
                            return Image.asset(
                              "assets/img/default_album_art/lofi-woman-album-cover-art_10.png",
                              width: deviceTypeIsTablet()
                                  ? media.width * 0.15
                                  : media.width * 0.42,
                              height: deviceTypeIsTablet()
                                  ? media.width * 0.15
                                  : media.width * 0.42,
                              fit: BoxFit.cover,
                            );
                          },
                        ),
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        deviceTypeIsTablet()
                            ? media.width * 0.2
                            : media.width * 0.5,
                      ),
                      child: WaveProgress(
                        size: deviceTypeIsTablet()
                            ? MediaQuery.of(context).size.width * 0.149
                            : MediaQuery.of(context).size.width * 0.418,
                        borderColor: Colors.transparent,
                        fillColor: Colors.blueAccent,
                        progress: 9.0,
                      ),
                    ),
                    SizedBox(
                      width: deviceTypeIsTablet()
                          ? media.width * 0.15
                          : media.width * 0.42,
                      height: deviceTypeIsTablet()
                          ? media.width * 0.15
                          : media.width * 0.42,
                      child: StreamBuilder<Duration>(
                        stream: audioPlayerPreview.onPositionChanged,
                        builder: (context, snapshot) {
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
                                  fontSize: 0,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              startAngle: 270,
                              angleRange: 360,
                              size: 350.0,
                            ),
                            min: 0,
                            max:
                                !sleekCircularSliderDurationPreview.isFinite ||
                                    sleekCircularSliderDurationPreview <= 0
                                ? 1.0
                                : sleekCircularSliderDurationPreview,

                            // The initValue.
                            initialValue:
                                sleekCircularSliderPositionPreview.isFinite
                                ? sleekCircularSliderPositionPreview.clamp(
                                    0.0,
                                    sleekCircularSliderDurationPreview <= 0
                                        ? 1.0
                                        : sleekCircularSliderDurationPreview,
                                  )
                                : 0.0,
                            onChange: (value) {
                              if (value < 0) {
                                return;
                              } else {
                                audioPlayerPreview.seek(
                                  Duration(seconds: value.toInt()),
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: deviceTypeIsTablet() ? 14 : 13),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StreamBuilder<Duration>(
                      stream: audioPlayerPreview.onPositionChanged,
                      builder: (context, snapshot) {
                        final position = snapshot.data ?? Duration.zero;
                        return Text(
                          formatDuration(position),
                          style: playerPreviewDurationTextStyles,
                        );
                      },
                    ),
                    Text(" | ", style: playerPreviewDurationTextStyles),
                    StreamBuilder<Duration?>(
                      stream: audioPlayerPreview.onDurationChanged,
                      builder: (context, snapshot) {
                        final duration = snapshot.data ?? Duration.zero;

                        return Text(
                          formatDuration(duration),
                          style: playerPreviewDurationTextStyles,
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: deviceTypeIsTablet() ? 10 : 1),
                Padding(
                  padding: EdgeInsets.fromLTRB(29, 0, 29, 0),
                  child: SizedBox(
                    height: deviceTypeIsTablet() ? 50 : 45,
                    child: Column(
                      children: [
                        SizedBox(
                          width: media.width * 0.9,
                          height: deviceTypeIsTablet()
                              ? media.width * 0.04
                              : media.width * 0.07,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              // Gets the width of Expanded
                              final double width = constraints.maxWidth;
                              return MarqueeText(
                                centerText: true,
                                // Forces rebuild when media changes
                                key: ValueKey(mediaName(mediaModel.name)),
                                maxWidth: width,
                                // Set dynamically based on layout
                                text: mediaName(mediaModel.name),
                                style: TextStyle(
                                  color: TColor.primaryText.withValues(
                                    alpha: 0.9,
                                  ),
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 55,
                      height: 55,
                      child: IconButton(
                        iconSize: 10,
                        onPressed: () async {
                          audioPlayerPreview.seek(
                            (await audioPlayerPreview.getCurrentPosition() ??
                                    Duration.zero) -
                                Duration(seconds: 5),
                          );
                        },
                        icon: Image.asset(
                          "assets/img/player/backward-5-seconds.png",
                          color: TColor.primaryText80,
                        ),
                      ),
                    ),
                    const SizedBox(width: 0),
                    StreamBuilder<audio_players.PlayerState>(
                      stream: audioPlayerPreview.onPlayerStateChanged,
                      builder: (context, snapshot) {
                        final playerState = snapshot.data;

                        if (playerState == audio_players.PlayerState.stopped ||
                            playerState == audio_players.PlayerState.paused ||
                            playerState ==
                                audio_players.PlayerState.completed ||
                            playerState == null) {
                          return SizedBox(
                            width: 62,
                            height: 62,
                            child: IconButton(
                              iconSize: 45,
                              onPressed: () async {
                                if (radioPlayer.playing) {
                                  radioPlayOrPause(
                                    context: context,
                                    radioStationCountryList:
                                        currentRadioStationCountryList,
                                  );
                                }
                                if (audioPlayerWasPlaying) {
                                  await audioPlayer.pause();
                                }
                                if (playerState ==
                                        audio_players.PlayerState.stopped ||
                                    playerState ==
                                        audio_players.PlayerState.completed ||
                                    playerState == null) {
                                  if (audioPlayer.playing == true) {
                                    audioPlayer.pause();
                                  }
                                  audioPlayerPreview.resume();
                                } else if (playerState ==
                                    audio_players.PlayerState.paused) {
                                  if (audioPlayer.playing == true) {
                                    audioPlayer.pause();
                                  }
                                  audioPlayerPreview.resume();
                                }
                              },
                              icon: Image.asset("assets/img/player/play.png"),
                            ),
                          );
                        } else {
                          return SizedBox(
                            width: 62,
                            height: 62,
                            child: IconButton(
                              iconSize: 45,
                              onPressed: () {
                                audioPlayerPreview.pause();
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
                    const SizedBox(width: 1),
                    SizedBox(
                      width: 55,
                      height: 55,
                      child: IconButton(
                        iconSize: 10,
                        onPressed: () async {
                          audioPlayerPreview.seek(
                            (await audioPlayerPreview.getCurrentPosition() ??
                                    Duration.zero) +
                                Duration(seconds: 5),
                          );
                        },
                        icon: Image.asset(
                          "assets/img/player/forward-5-seconds.png",
                          color: TColor.primaryText80,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () async {
                        await addMediaToPlaylist(
                          context: context,
                          mediaPath: mediaModel.path,
                          audioRoute: audioRoute,
                        );

                        // Get the current playlist index
                        playbackQueueLength = audioPlayer.audioSources.length;
                        rebuildPlaybackQueueLengthNotifier();
                      },

                      style: TextButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 10,
                          bottom: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(
                          context,
                        )!.add_to_queue_all_capitalized,
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
