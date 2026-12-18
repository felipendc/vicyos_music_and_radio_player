import 'package:flutter/foundation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';

List<RadioStationInfo> userCountryLocation() {
  String countryCode = PlatformDispatcher.instance.locale.countryCode ?? 'BR';

  switch (countryCode) {
    case 'BR':
      return radioStationListBrazil;

    case 'US':
      return radioStationListUnitedStates;

    case 'GB':
      return radioStationListUnitedKingdom;

    case 'CA':
      return radioStationListCanada;

    case 'AU':
      return radioStationListAustralia;

    default:
      return radioStationListBrazil;
  }
}
