
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/open_radio_screen_button_widget.dart';
import 'package:vicyos_music/app/radio_player/controller/radio_tabview_controller.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/radio_scrollbar/radio_stations_scrollbar_helpers.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_appbar_close_button.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_appbar_fav_button.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_appbar_power_button.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_appbar_title_and_subtitle.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_scrollable_tab_bar_widget.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_search_box_widget.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_rotating_aura_avatar_about_widget.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_station_appbar_recording_button.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

final GlobalKey mainRadioScreenKey = GlobalKey();

bool useCountryCodeAsDefaultTab = true;

class RadioStationsScreen extends StatelessWidget {
  final GlobalKey scaffoldKey;

  const RadioStationsScreen({
    super.key,
    required this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    // Set the user default tab based on their country,
    // only when the radio is open for the first time the app is open.
    if (useCountryCodeAsDefaultTab) {
      // Get user country code
      getUserCountryCode();
      useCountryCodeAsDefaultTab = false;
    }

    // Animate the radio scroll bar when the radio home screen is open
    if (useRadioTabScrollAnimation) {
      // If the radio is streaming, set its country as the default tab and tabview
      if (currentRadioStationCountryStreaming != 'RadioCountries.none' &&
          currentRadioStationCountryStreaming != "") {
        currentRadioStationTab = RadioCountries.values
            .byName(currentRadioStationCountryStreaming.split(".").last);
      }
    }

    return SafeArea(
      child: Scaffold(
        body: StreamBuilder<void>(
            stream: updateRadioScreensStreamController.stream,
            builder: (context, snapshot) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 2, 8, 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              RadioAppbarTitleAndSubtitle(
                                title: AppLocalizations.of(context)!.online,
                                subtitle: AppLocalizations.of(context)!.radio,
                              ),
                              SizedBox(
                                child: Row(
                                  children: [
                                    RadioAppbarCloseButton(
                                      iconColor: Colors.white70,
                                    ),
                                    RadioStationAppbarRecordingButton(),
                                    RadioAppbarFavButton(),
                                    RadioAppbarPowerButton(),
                                    RotatingAuraAvatarClickableButton(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        RadioHomeScreenSearchBox(),
                        SizedBox(height: 5),
                        RadioScrollableTabBar(),
                      ],
                    ),
                  ),

                  // Radio Station Countries Listview:
                  RadioCountryTabView(),
                ],
              );
            }),
      ),
    );
  }
}