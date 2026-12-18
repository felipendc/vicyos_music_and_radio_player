import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class TabletMainPlayerDisplayRadioStreamingAndMediaCurrentIndex
    extends StatelessWidget {
  const TabletMainPlayerDisplayRadioStreamingAndMediaCurrentIndex({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        isRadioOn
            ? StreamBuilder<void>(
                stream: radioPlayer.playerEventStream,
                builder: (context, snapshot) {
                  // Check if snapshot has data
                  if (!isRadioOn) {
                    return Text(
                      '0',
                      style:
                          TextStyle(color: TColor.secondaryText, fontSize: 15),
                    );
                  }

                  return Text(
                    "${currentRadioIndex + 1}",
                    style: TextStyle(color: TColor.secondaryText, fontSize: 15),
                  );
                },
              )
            : StreamBuilder<void>(
                stream: currentMediaNameStreamController.stream,
                builder: (context, snapshot) {
                  return Text(
                    (audioPlayer.audioSources.isEmpty)
                        ? '0'
                        : '${currentIndex + 1}',
                    style: TextStyle(color: TColor.secondaryText, fontSize: 14),
                  );
                }),
        isRadioOn
            ? StreamBuilder<void>(
                stream: radioPlayer.playerEventStream,
                builder: (context, snapshot) {
                  return Text(
                    isRadioOn
                        ? " ${AppLocalizations.of(context)!.prepositionOf} ${radioPlayer.audioSources.length}"
                        : " ${AppLocalizations.of(context)!.prepositionOf} 0",
                    style: TextStyle(color: TColor.secondaryText, fontSize: 15),
                  );
                },
              )
            : StreamBuilder<void>(
                stream: rebuildPlaybackQueueLengthController.stream,
                builder: (context, snapshot) {
                  return Text(
                    " ${AppLocalizations.of(context)!.prepositionOf} $playbackQueueLength",
                    style: TextStyle(color: TColor.secondaryText, fontSize: 14),
                  );
                },
              ),
      ],
    );
  }
}
