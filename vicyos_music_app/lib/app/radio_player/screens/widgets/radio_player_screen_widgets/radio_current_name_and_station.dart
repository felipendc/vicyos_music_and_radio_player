import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/marquee_text_widget.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RadioCurrentNameAndStation extends StatelessWidget {
  final Size media;
  const RadioCurrentNameAndStation({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(29, 0, 29, 0),
      child: SizedBox(
        height: 65,
        child: StreamBuilder<void>(
          stream: radioPlayer.sequenceStateStream,
          builder: (context, snapshot) {
            return Column(
              children: [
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
                        key: ValueKey(currentRadioStationID),
                        // Set dynamically based on layout
                        maxWidth: width,
                        text: isRadioOn
                            ? currentRadioStationName
                            : AppLocalizations.of(context)!
                                .the_radio_is_turned_off,
                        style: TextStyle(
                          color: TColor.primaryText.withValues(alpha: 0.9),
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(35, 0, 35, 0),
                  child: Text(
                    isRadioOn
                        ? currentRadioStationLocation.isEmpty
                            ? AppLocalizations.of(context)!.ellipsis
                            : currentRadioStationLocation
                        : AppLocalizations.of(context)!.ellipsis,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: TColor.secondaryText,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
