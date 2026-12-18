import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';

class RadioMainPlayerMediaControls extends StatelessWidget {
  const RadioMainPlayerMediaControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: IconButton(
            iconSize: 10,
            onPressed: () async {
              await radioSeekToPrevious(context);
            },
            icon: Image.asset(
              "assets/img/player/previous_song.png",
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        StreamBuilder<PlayerState>(
          stream: radioPlayer.playerStateStream,
          builder: (context, snapshot) {
            final playerState = snapshot.data;
            final playing = playerState?.playing;
            if (playing != true) {
              return SizedBox(
                width: 82,
                height: 82,
                child: IconButton(
                  iconSize: 45,
                  onPressed: () async {
                    radioPlayOrPause(
                      context: context,
                      radioStationCountryList: currentRadioStationCountryList,
                    );
                  },
                  icon: Image.asset(
                    "assets/img/player/round-play-button_icon.png",
                  ),
                ),
              );
            } else {
              return SizedBox(
                width: 82,
                height: 82,
                child: IconButton(
                  iconSize: 45,
                  onPressed: () {
                    radioPlayOrPause(
                      context: context,
                      radioStationCountryList: currentRadioStationCountryList,
                    );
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
        const SizedBox(
          width: 10,
        ),
        SizedBox(
          width: 60,
          height: 60,
          child: IconButton(
            onPressed: () async {
              await radioSeekToNext(context);
            },
            icon: Image.asset(
              "assets/img/player/next_song.png",
            ),
          ),
        ),
      ],
    );
  }
}
