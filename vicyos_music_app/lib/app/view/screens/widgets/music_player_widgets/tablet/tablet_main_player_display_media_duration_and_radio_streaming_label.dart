import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class TabletMainPlayerDisplayMediaDurationAndRadioStreamingLabel
    extends StatelessWidget {
  const TabletMainPlayerDisplayMediaDurationAndRadioStreamingLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return isRadioOn
        ? Text(
            AppLocalizations.of(context)!.streaming_all_capitalized,
            style: TextStyle(color: TColor.secondaryText, fontSize: 14),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              StreamBuilder<void>(
                stream: clearPlaybackQueueStreamController.stream,
                builder: (context, snapshot) {
                  return StreamBuilder<void>(
                    stream: currentMediaDurationPositionStreamController.stream,
                    builder: (context, snapshot) {
                      return Text(
                        formatDuration(currentMediaDurationPosition),
                        style: TextStyle(
                            color: TColor.secondaryText, fontSize: 14),
                      );
                    },
                  );
                },
              ),
              Text(
                " | ",
                style: TextStyle(color: TColor.secondaryText, fontSize: 14),
              ),
              StreamBuilder(
                stream: clearPlaybackQueueStreamController.stream,
                builder: (context, snapshot) {
                  return StreamBuilder<void>(
                    stream: currentMediaDurationPositionStreamController.stream,
                    builder: (context, snapshot) {
                      return Text(
                        formatDuration(currentMediaTotalDuration),
                        style: TextStyle(
                            color: TColor.secondaryText, fontSize: 14),
                      );
                    },
                  );
                },
              ),
            ],
          );
  }
}
