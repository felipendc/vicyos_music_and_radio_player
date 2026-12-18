
import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_subtitle_widget.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_title_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/listview_widgets/radio_listview_trailing.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/listview_widgets/radio_logo.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/textfield_widgets/radio_search_textfield_widget.dart';
import 'package:vicyos_music/app/radio_player/widgets/radio_music_visualizer.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/search_bar_handler/search_songs_stations_handler.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart'
    show AppLocalizations;

class RadioSearchScreen extends StatelessWidget {
  const RadioSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();

    // Set the preferred orientations to landscape mode when this screen is built
    setScreenOrientation();

    return Scaffold(
      backgroundColor: const Color(0xff181B2C), // Dark background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xff181B2C),
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: IconButton(
            splashRadius: 20,
            onPressed: () async {
              Navigator.pop(context);
            },
            icon: Image.asset(
              "assets/img/menu/arrow_back_ios.png",
              color: TColor.lightGray,
              height: 20,
              width: 20,
            ),
          ),
        ),
        title: RadioSearchTextField(),
      ),
      body: StreamBuilder<Searching>(
        stream: isSearchingMediaStreamController.stream,
        builder: (context, snapshot) {
          final isSearching = snapshot.data;
          if (isSearching == Searching.searching) {
            return Column(
              children: [
                const SizedBox(
                  height: 20,
                ),
                Center(
                  child: LoadingAnimationWidget.staggeredDotsWave(
                    size: 40,
                  ),
                ),
                Text(AppLocalizations.of(context)!.just_a_sec),
              ],
            );
          } else if (isSearching == Searching.finished) {
            return Padding(
              padding: const EdgeInsets.only(top: 4),
              child: StreamBuilder<void>(
                stream: updateRadioScreensStreamController.stream,
                builder: (context, snapshot) {
                  return ListView.separated(
                    padding: const EdgeInsets.only(bottom: 112),
                    itemCount: foundStations.length,
                    itemBuilder: (context, index) {
                      return SizedBox(
                        height: 67,
                        child: GestureDetector(
                          onLongPress: () {},
                          child: ListTile(
                            key: ValueKey(foundStations[index].radioStationUrl),
                            leading: Container(
                              padding: EdgeInsets.symmetric(horizontal: 5),
                              child: (foundStations[index].radioStationId ==
                                  currentRadioStationID)
                                  ? Padding(
                                padding: const EdgeInsets.only(
                                    top: 10.0, left: 2.0, bottom: 10.0),
                                child: SizedBox(
                                  height: 27,
                                  width: 30,
                                  child: RadioMusicVisualizer(
                                    barCount: 6,
                                  ),
                                ),
                              )
                                  : RadioLogoImage(
                                radioLogo:
                                foundStations[index].radioStationLogo,
                              ),
                            ),
                            title: ListviewTextTitle(
                              title: foundStations[index].radioStationName,
                            ),
                            subtitle: ListviewTextSubtitle(
                              subtitle:
                              foundStations[index].radioStationLocation,
                            ),
                            trailing: RadioListviewTrailing(
                              radioStation: foundStations[index],
                            ),
                            onTap: () async {
                              if (IAPService().isPro) {
                                // Stop radio favorite radio station heartbeat effect
                                favoriteRadioStationHeartbeatEffect.stop();

                                await playSearchedRadioStation(
                                  radioRoute: RadioRoute.stationList,
                                  context: context,
                                  index: index,
                                  searchedRadioStationCountryList:
                                  foundStations,
                                );
                              } else {
                                // Show Radio Mini Player
                                hideMiniRadioPlayerNotifier(true);

                                showModalBottomSheet<void>(
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  context: context,
                                  builder: (BuildContext context) {
                                    // Close bottom sheet when the purchase was successfully complete
                                    IAPService().onPurchaseSuccess = () async {
                                      if (Navigator.of(context).canPop()) {
                                        Navigator.of(context).pop();
                                      }
                                      purchaseAndRestoreProVersionSnackBar(
                                        context: context,
                                        text: AppLocalizations.of(context)!
                                            .purchase_status,
                                        message: AppLocalizations.of(context)!
                                            .purchase_completed_successfully,
                                      );

                                      // Play selected station
                                      if (IAPService().isPro) {
                                        await playSearchedRadioStation(
                                          radioRoute: RadioRoute.stationList,
                                          context: context,
                                          index: index,
                                          searchedRadioStationCountryList:
                                          foundStations,
                                        );
                                      }
                                    };

                                    // Close bottom sheet when the purchase was restored successfully
                                    IAPService().onRestoreSuccess = () async {
                                      if (Navigator.of(context).canPop()) {
                                        Navigator.of(context).pop();
                                      }
                                      purchaseAndRestoreProVersionSnackBar(
                                        context: context,
                                        text: AppLocalizations.of(context)!
                                            .purchase_status,
                                        message: AppLocalizations.of(context)!
                                            .purchase_restored,
                                      );

                                      // Play selected station
                                      if (IAPService().isPro) {
                                        await playSearchedRadioStation(
                                          radioRoute: RadioRoute.stationList,
                                          context: context,
                                          index: index,
                                          searchedRadioStationCountryList:
                                          foundStations,
                                        );
                                      }
                                    };
                                    return const BuyProVersionScreen();
                                  },
                                ).whenComplete(
                                      () {
                                    // Hide radio mini player if it is open
                                    hideMiniRadioPlayerNotifier(false);
                                  },
                                );
                              }
                            },
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return Container();
                    },
                  );
                },
              ),
            );
          } else if (isSearching == Searching.nothingFound) {
            return Column(
              children: [
                SizedBox(
                  height: 20,
                ),
                Center(
                  child: Text(AppLocalizations.of(context)!.no_search_results,
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          } else {
            return Container();
          }
        },
      ),
    );
  }
}