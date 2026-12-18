import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/listview_widgets/radio_station_listview.dart';

class RadioCountryTabView extends StatelessWidget {
  RadioCountryTabView({super.key});

  // It is good to keep this map properties with the same order from the radio tab bar, just for reference
  final Map<RadioCountries, int> _tabs = {
    RadioCountries.none: 0,
    RadioCountries.brazil: 1,
    RadioCountries.unitedStates: 2,
    RadioCountries.unitedKingdom: 3,
    RadioCountries.canada: 4,
    RadioCountries.australia: 5,
  };

  bool get _isMovingRight =>
      (_tabs[currentRadioStationTab] ?? 0) > (_tabs[lastRadioStationTab] ?? 0);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: StreamBuilder(
        stream: radioCountriesNavBarStreamController.stream,
        builder: (context, snapshot) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              final isIncoming = child.key == ValueKey(currentRadioStationTab);

              final beginOffset = isIncoming
                  ? (_isMovingRight ? const Offset(1, 0) : const Offset(-1, 0))
                  : (_isMovingRight ? const Offset(-1, 0) : const Offset(1, 0));

              final offsetAnimation = Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(animation);

              return SlideTransition(position: offsetAnimation, child: child);
            },
            child: KeyedSubtree(
              key: ValueKey(currentRadioStationTab),
              child: _buildRadioStationCountryWidget(),
            ),
          );
        },
      ),
    );
  }

  RadioStationCountryListview _buildRadioStationCountryWidget() {
    switch (currentRadioStationTab) {
      case RadioCountries.brazil:
        return RadioStationCountryListview(
          radioStationCountryList: radioStationListBrazil,
          countryNameForKey: RadioCountries.brazil.toString(),
        );

      case RadioCountries.unitedStates:
        return RadioStationCountryListview(
          radioStationCountryList: radioStationListUnitedStates,
          countryNameForKey: RadioCountries.unitedStates.toString(),
        );

      case RadioCountries.unitedKingdom:
        return RadioStationCountryListview(
          radioStationCountryList: radioStationListUnitedKingdom,
          countryNameForKey: RadioCountries.unitedKingdom.toString(),
        );

      case RadioCountries.canada:
        return RadioStationCountryListview(
          radioStationCountryList: radioStationListCanada,
          countryNameForKey: RadioCountries.canada.toString(),
        );

      case RadioCountries.australia:
        return RadioStationCountryListview(
          radioStationCountryList: radioStationListAustralia,
          countryNameForKey: RadioCountries.australia.toString(),
        );
      case RadioCountries.none:
        return RadioStationCountryListview(
          radioStationCountryList: radioStationListBrazil,
          countryNameForKey: RadioCountries.brazil.toString(),
        );
    }
  }
}
