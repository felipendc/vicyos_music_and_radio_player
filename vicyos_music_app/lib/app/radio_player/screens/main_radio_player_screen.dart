import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/volume_slider_widgets/volume_slider_with_label_widget.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_player_screen_widgets/radio_current_name_and_station.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_player_screen_widgets/radio_display_streaming_index.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_player_screen_widgets/radio_main_player_media_controls.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_player_screen_widgets/radio_main_player_toggles.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_player_screen_widgets/radio_sleek_circular_slider.dart';
import 'package:vicyos_music/app/radio_player/widgets/radio_appbar.dart';
import 'package:vicyos_music/app/radio_player/widgets/radio_music_visualizer.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';

final List<int> duration = [900, 700, 600, 800, 500];
final GlobalKey mainRadioPlayerViewKey = GlobalKey();

class MainRadioPlayerView extends StatelessWidget {
  final GlobalKey scaffoldKey;

  const MainRadioPlayerView({
    super.key,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    Size media = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: mainRadioPlayerViewAppBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(
              height: 20,
            ),
            RadioSleekCircularSlider(
              media: media,
            ),
            const SizedBox(
              height: 15,
            ),
            RadioDisplayStreamingIndex(),
            const SizedBox(
              height: 15,
            ),
            RadioCurrentNameAndStation(media: media),
            const SizedBox(
              height: 28,
            ),
            SizedBox(
              height: 50,
              width: media.width * 0.5,
              child: RadioMusicVisualizer(
                barCount: 26,
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            RadioMainPlayerToggles(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(
                    right: 10,
                    left: 10,
                    top: 2,
                    bottom: 2,
                  ),
                  child: volumeSliderWithLabel(context),
                )
              ],
            ),
            SizedBox(
              height: 10,
            ),
            RadioMainPlayerMediaControls(),
          ],
        ),
      ),
    );
  }
}
