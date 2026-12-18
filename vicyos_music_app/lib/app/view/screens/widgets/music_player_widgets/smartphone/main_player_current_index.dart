import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class MainPlayerCurrentIndex extends StatelessWidget {
  const MainPlayerCurrentIndex({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        StreamBuilder(
          stream: clearPlaybackQueueStreamController.stream,
          builder: (context, snapshot) {
            return StreamBuilder<void>(
              stream: currentMediaNameStreamController.stream,
              builder: (context, snapshot) {
                return Text(
                  (audioPlayer.audioSources.isEmpty)
                      ? '0'
                      : '${currentIndex + 1}',
                  style: mainPlayerDurationAndIndexTextStyles,
                );
              },
            );
          },
        ),
        StreamBuilder<void>(
          stream: rebuildPlaybackQueueLengthController.stream,
          builder: (context, snapshot) {
            return Text(
              " ${AppLocalizations.of(context)!.prepositionOf} $playbackQueueLength",
              style: mainPlayerDurationAndIndexTextStyles,
            );
          },
        ),
      ],
    );
  }
}
