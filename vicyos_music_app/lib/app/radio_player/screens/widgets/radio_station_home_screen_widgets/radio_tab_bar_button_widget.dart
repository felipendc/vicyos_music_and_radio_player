import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/widgets/home_screen/home_screen_tab_bar_widgets/aurora_bar.dart';

class RadioTabBarButton extends StatelessWidget {
  final String title;
  final RadioCountries countryNameEnum;
  const RadioTabBarButton({
    super.key,
    required this.title,
    required this.countryNameEnum,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: SizedBox(
        height: 32,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: "RobotoRegular",
                color: (currentRadioStationTab == countryNameEnum)
                    ? TColor.primaryText
                    : Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),

            // ----  SELECTED TAB AND CURRENT STREAMING ROUTE START  -----------------
            // Show Aurora Bar
            if (currentRadioStationCountryStreaming ==
                countryNameEnum.toString())
              Positioned(
                top: 29,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(80),
                  child: SizedBox(width: 40, child: const AuroraBar(height: 3)),
                ),
              ),

            // Show selected tab only
            if (currentRadioStationCountryStreaming !=
                    countryNameEnum.toString() &&
                currentRadioStationTab == countryNameEnum)
              Positioned(
                top: 29,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(80),
                  child: SizedBox(
                    width: 40,
                    child: Container(color: Colors.white70, height: 3),
                  ),
                ),
              ),

            // ----  SELECTED TAB AND CURRENT STREAMING ROUTE END  -----------------
          ],
        ),
      ),
      onTap: () {
        lastRadioStationTab = currentRadioStationTab;
        currentRadioStationTab = countryNameEnum;
        radioCountriesTabBarNotifier();
      },
    );
  }
}
