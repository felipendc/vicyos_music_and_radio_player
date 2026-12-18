import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';

class MainPlayerDisplayDuration extends StatelessWidget {
  const MainPlayerDisplayDuration({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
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
                  style: mainPlayerDurationAndIndexTextStyles,
                );
              },
            );
          },
        ),
        Text(" | ", style: mainPlayerDurationAndIndexTextStyles),
        StreamBuilder(
          stream: clearPlaybackQueueStreamController.stream,
          builder: (context, snapshot) {
            return StreamBuilder<void>(
              stream: currentMediaTotalDurationStreamController.stream,
              builder: (context, snapshot) {
                return Text(
                  formatDuration(currentMediaTotalDuration),
                  style: mainPlayerDurationAndIndexTextStyles,
                );
              },
            );
          },
        ),
      ],
    );
  }
}
