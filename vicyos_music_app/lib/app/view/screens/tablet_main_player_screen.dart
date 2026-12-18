import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/bottom_sheet_and_players_appbars_widget.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_widget.dart';
import 'package:vicyos_music/app/common_widgets/volume_slider_widgets/volume_slider_with_label_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/widgets/radio_music_visualizer.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/tablet/main_player_media_name_radio_name_station_and_folder_name.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/tablet/tablet_main_media_and_radio_player_sleek_circular_slider.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/tablet/tablet_main_player_display_media_duration_and_radio_streaming_label.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/tablet/tablet_main_player_display_radio_streaming_and_media_current_index.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/tablet/tablet_main_radio_and_music_player_controls.dart';
import 'package:vicyos_music/app/view/screens/widgets/music_player_widgets/tablet/tablet_main_radio_and_music_player_toggles.dart';

// Add to toggles screen
ModalRoute<dynamic>? playingQueueBottomSheetTabletContext;
ModalRoute<dynamic>? radioPlayerPlaybackSpeedBottomSheetTabletContext;
ModalRoute<dynamic>? audioPlayerPlaybackSpeedBottomSheetTabletContext;
ModalRoute<dynamic>? playerPreviewAppBarActionsBottomSheetTabletContext;

final List<int> duration = [900, 700, 600, 800, 500];
final GlobalKey mainPlayerViewTabletKey = GlobalKey();

class TabletMainPlayerScreen extends StatelessWidget {
  final GlobalKey scaffoldKey;

  const TabletMainPlayerScreen({super.key, required this.scaffoldKey});

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to landscape mode when this screen is built
    setScreenOrientation();

    var media = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: mainPlayerViewAppBarTablet(
        context: context,
        audioRoute: mediaCurrentRouteType,
      ),
      body: StreamBuilder(
        stream: switchingToRadioStreamController.stream,
        builder: (context, asyncSnapshot) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 9),
                TabletMainMediaAndRadioPlayerSleekCircularSlider(media: media),
                SizedBox(height: isRadioOn ? 14 : 15),
                TabletMainPlayerDisplayMediaDurationAndRadioStreamingLabel(),
                const SizedBox(height: 1),
                TabletMainPlayerDisplayRadioStreamingAndMediaCurrentIndex(),
                SizedBox(height: 15),
                MainPlayerMediaNameRadioNameStationAndFolderName(media: media),
                const SizedBox(height: 28),
                isRadioOn
                    ? SizedBox(
                        height: 40,
                        width: media.width * 0.24,
                        child: RadioMusicVisualizer(barCount: 26),
                      )
                    : SizedBox(
                        height: 40,
                        width: media.width * 0.24,
                        child: MusicVisualizer(barCount: 26),
                      ),
                const SizedBox(height: 20),
                TabletMainRadioAndMusicPlayerToggles(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(
                        right: 10,
                        left: 10,
                        top: 0,
                        bottom: 0,
                      ),
                      child: volumeSliderWithLabel(context),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                TabletMainRadioAndMusicPlayerControls(),
              ],
            ),
          );
        },
      ),
    );
  }
}
