import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/open_radio_screen_button_widget.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/text_separator_widget.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/radio_scrollbar/radio_stations_scrollbar_helpers.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/radio_scrollbar/scroll_controller.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_tab_bar_arrows_widget.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_tab_bar_button_widget.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

final Map<RadioCountries, GlobalKey> radioGlobalKeys = {
  RadioCountries.brazil: GlobalKey(),
  RadioCountries.unitedStates: GlobalKey(),
  RadioCountries.unitedKingdom: GlobalKey(),
  RadioCountries.canada: GlobalKey(),
  RadioCountries.australia: GlobalKey(),
};

class RadioScrollableTabBar extends StatelessWidget {
  const RadioScrollableTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    // This is a way to run a code after the screen is fully loaded.
    // This is crucial for this specific case
    // Using it in an inappropriate location may cause problems.
    // Specially if you are using a late variable in the same Widget buil(){...}
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // If nothing is being streamed, scroll to the current or default station tab
      // else, scroll to the currentRadioStationCountryStreaming
      if (currentRadioStationCountryStreaming == 'RadioCountries.none' ||
          currentRadioStationCountryStreaming.isEmpty) {
        scrollToCountry(currentRadioStationTab);
      } else {
        // Use the tab bar scroll animation when the radio is turned on.
        if (useRadioTabScrollAnimation) {
          scrollToCountry(RadioCountries.values
              .byName(currentRadioStationCountryStreaming.split(".").last));
          // Then, turn the animation off to avoid animation all the time a new radio is played
          useRadioTabScrollAnimation = false;
        }
      }
    });

    return Padding(
      padding: const EdgeInsets.only(left: 14, right: 14),
      child: SizedBox(
        height: 37,
        child: StreamBuilder(
            stream: radioCountriesNavBarStreamController.stream,
            builder: (context, asyncSnapshot) {
              return Stack(
                children: [
                  RadioTabBarLeftArrow(),
                  Padding(
                    padding: EdgeInsets.only(left: 30, right: 30),
                    child: SingleChildScrollView(
                      controller: radioCountriesTabScrollController,
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          RadioTabBarButton(
                            key: radioGlobalKeys[RadioCountries.brazil],
                            title: AppLocalizations.of(context)!
                                .country_name_brazil,
                            countryNameEnum: RadioCountries.brazil,
                          ),
                          TextSeparator(),
                          RadioTabBarButton(
                            key: radioGlobalKeys[RadioCountries.unitedStates],
                            title: AppLocalizations.of(context)!
                                .country_name_united_states,
                            countryNameEnum: RadioCountries.unitedStates,
                          ),
                          TextSeparator(),
                          RadioTabBarButton(
                            key: radioGlobalKeys[RadioCountries.unitedKingdom],
                            title: AppLocalizations.of(context)!
                                .country_name_united_kingdom,
                            countryNameEnum: RadioCountries.unitedKingdom,
                          ),
                          TextSeparator(),
                          RadioTabBarButton(
                            key: radioGlobalKeys[RadioCountries.canada],
                            title: AppLocalizations.of(context)!
                                .country_name_canada,
                            countryNameEnum: RadioCountries.canada,
                          ),
                          TextSeparator(),
                          RadioTabBarButton(
                            key: radioGlobalKeys[RadioCountries.australia],
                            title: AppLocalizations.of(context)!
                                .country_name_australia,
                            countryNameEnum: RadioCountries.australia,
                          ),
                        ],
                      ),
                    ),
                  ),
                  RadioTabBarRightArrow(),
                ],
              );
            }),
      ),
    );
  }
}
