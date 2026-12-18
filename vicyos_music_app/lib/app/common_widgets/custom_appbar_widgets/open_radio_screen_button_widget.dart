import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/screens/radio_station_main_screen.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/database/database.dart';

late bool useRadioTabScrollAnimation;

class OpenRadioScreenButton extends StatelessWidget {
  const OpenRadioScreenButton({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: updateRadioScreensStreamController.stream,
      builder: (context, asyncSnapshot) {
        return Stack(
          children: [
            Positioned(
              height: 78,
              child: (isRadioOn)
                  ? Padding(
                      padding: EdgeInsets.only(
                        left: deviceTypeIsTablet() ? 11.2 : 9.8,
                      ),
                      child: LoadingAnimationWidget.progressiveDots(
                        color: TColor.lightGray, // Colors.green,
                        size: 20,
                      ),
                    )
                  : Container(),
            ),
            Material(
              color: Colors.transparent,
              // color: Colors.white30,
              child: SizedBox(
                width: deviceTypeIsTablet() ? 43 : 40,
                height: 43,
                child: IconButton(
                  splashRadius: 20,
                  iconSize: 20,
                  onPressed: () async {
                    useRadioTabScrollAnimation = true;
                    // Show Radio Mini Player
                    hideMiniRadioPlayerNotifier(false);

                    // Hide Mini Player
                    hideMiniPlayerNotifier(true);

                    Navigator.push(
                      context,
                      slideRightLeftTransition(
                        RadioStationsScreen(scaffoldKey: mainRadioScreenKey),
                      ),
                    ).whenComplete(() {
                      // Hide radio mini player if it is open
                      hideMiniRadioPlayerNotifier(true);
                      // "When the bottom sheet is closed, send a signal to show the mini player again."
                      hideMiniPlayerNotifier(false);
                    });

                    // Search for radio station updates
                    await AppDatabase.instance.searchForRadioStationUpdates(
                      context: context,
                    );
                  },
                  icon: SizedBox(
                    height: 60,
                    child: Image.asset(
                      "assets/img/radio/radio_icon.png",
                      color: TColor.lightGray,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
