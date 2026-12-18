import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/radio_station_home_screen_widgets/radio_scrollable_tab_bar_widget.dart';

void getUserCountryCode() {
  String countryCode = PlatformDispatcher.instance.locale.countryCode ?? 'BR';

  switch (countryCode) {
    case 'BR':
      currentRadioStationTab = RadioCountries.brazil;
      break;

    case 'US':
      currentRadioStationTab = RadioCountries.unitedStates;
      break;

    case 'GB':
      currentRadioStationTab = RadioCountries.unitedKingdom;
      break;

    case 'CA':
      currentRadioStationTab = RadioCountries.canada;
      break;

    case 'AU':
      currentRadioStationTab = RadioCountries.australia;
      break;

    default:
      currentRadioStationTab = RadioCountries.brazil;
  }
}

void scrollToCountry(RadioCountries country) {
  final context = radioGlobalKeys[country]!.currentContext;

  if (context != null) {
    Scrollable.ensureVisible(
      context,
      duration: Duration(milliseconds: 700),
      curve: Curves.easeInOut,
    );
  }
}
