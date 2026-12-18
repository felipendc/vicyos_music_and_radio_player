import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RadioDisplayStreamingIndex extends StatelessWidget {
  const RadioDisplayStreamingIndex({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context)!.streaming_all_capitalized,
              style: TextStyle(
                color: TColor.secondaryText,
                fontSize: 15,
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 5,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StreamBuilder<void>(
              stream: updateRadioScreensStreamController.stream,
              builder: (context, snapshot) {
                // Check if snapshot has data
                if (!isRadioOn) {
                  return Text(
                    '0',
                    style: TextStyle(color: TColor.secondaryText, fontSize: 15),
                  );
                }
                return Text(
                  "${currentRadioIndex + 1}",
                  style: TextStyle(color: TColor.secondaryText, fontSize: 15),
                );
              },
            ),
            StreamBuilder<void>(
              stream: updateRadioScreensStreamController.stream,
              builder: (context, snapshot) {
                return Text(
                  isRadioOn
                      ? " ${AppLocalizations.of(context)!.prepositionOf} ${radioPlayer.audioSources.length}"
                      : " ${AppLocalizations.of(context)!.prepositionOf} 0",
                  style: TextStyle(color: TColor.secondaryText, fontSize: 15),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
