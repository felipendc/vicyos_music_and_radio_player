import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/bottom_sheet_and_players_appbars_widget.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_widget.dart';
import 'package:vicyos_music/app/common_widgets/volume_slider_widgets/volume_slider_with_label_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/smartphone/main_player_current_index.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/smartphone/main_player_current_name_and_folder.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/smartphone/main_player_display_duration.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/smartphone/main_player_media_controls.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/smartphone/main_player_sleek_circular_slider.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/smartphone/main_player_toggles.dart';

final List<Color> colors = [
  TColor.focus,
  TColor.secondaryEnd,
  TColor.focusStart,
  Colors.blue[900]!,
];

final List<int> duration = [900, 700, 600, 800, 500];

class MainPlayerView extends StatelessWidget {
  const MainPlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    var media = MediaQuery.sizeOf(context);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: mainPlayerViewAppBar(
        context: context,
        audioRoute: mediaCurrentRouteType,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          MainPlayerSleekCircularSlider(media: media),
          const SizedBox(height: 15),
          MainPlayerDisplayDuration(),
          const SizedBox(height: 1),
          MainPlayerCurrentIndex(),
          const SizedBox(height: 18),
          MainPlayerCurrentNameAndFolder(media: media),
          const SizedBox(height: 28),
          SizedBox(
            height: 50,
            width: media.width * 0.5,
            child: MusicVisualizer(barCount: 26),
          ),
          const SizedBox(height: 10),
          MainPlayerToggles(),

          Container(
            margin: const EdgeInsets.only(
              right: 10,
              left: 10,
              top: 2,
              bottom: 2,
            ),
            child: volumeSliderWithLabel(context),
          ),

          SizedBox(height: 10),
          MainPlayerMediaControls(),
        ],
      ),
    );
  }
}