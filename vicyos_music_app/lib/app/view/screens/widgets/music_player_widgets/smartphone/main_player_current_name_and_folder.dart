import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/marquee_text_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class MainPlayerCurrentNameAndFolder extends StatelessWidget {
  final Size media;
  const MainPlayerCurrentNameAndFolder({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(29, 0, 29, 0),
      child: SizedBox(
        height: 65,
        child: StreamBuilder<void>(
          stream: currentMediaNameStreamController.stream,
          builder: (context, snapshot) {
            return StreamBuilder<void>(
              stream: clearPlaybackQueueStreamController.stream,
              builder: (context, snapshot) {
                return Column(
                  children: [
                    const SizedBox(height: 3),
                    SizedBox(
                      width: media.width * 0.9,
                      height: media.width * 0.07,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Gets the width of Expanded
                          final double width = constraints.maxWidth;
                          return MarqueeText(
                            centerText: true,
                            // Forces rebuild when media changes
                            key: ValueKey(currentMediaName),
                            // Set dynamically based on layout
                            maxWidth: width,
                            text: audioPlayer.audioSources.isEmpty
                                ? AppLocalizations.of(
                                    context,
                                  )!.the_queue_is_empty
                                : currentMediaName,
                            style: TextStyle(
                              color: TColor.primaryText.withValues(alpha: 0.9),
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 7),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(35, 0, 35, 0),
                      child: Text(
                        audioPlayer.audioSources.isEmpty
                            ? AppLocalizations.of(
                                context,
                              )!.the_song_folder_will_be_displayed_here
                            : currentFolderPath,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          letterSpacing: 0.2,
                          fontFamily: "RobotoRegular",
                          color: TColor.secondaryText,
                          fontVariations: [
                            FontVariation('wdth', 100),
                            FontVariation('wght', 430),
                          ],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
