import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RadioStationAppbarRecordingButton extends StatelessWidget {
  const RadioStationAppbarRecordingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return deviceTypeIsTablet()
        ? Container()
        : Column(
            children: [
              SizedBox(
                width: 40,
                height: 59,
                child: Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    IconButton(
                      splashRadius: 18,
                      onPressed: () async {
                        if (IAPService().isPro) {
                          if (isRadioOn) {
                            if (streamRecorder.isRecording) {
                              streamRecorder.stopRecording();
                              showRadioPlaybackSpeedWarningSnackBar(
                                context: context,
                                text: AppLocalizations.of(
                                  context,
                                )!.radio_recording,
                                message: AppLocalizations.of(
                                  context,
                                )!.radio_recording_saved_successfully,
                              );
                            } else {
                              if (radioPlayer.audioSources.isNotEmpty) {
                                if (currentRadioStationWasPaused) {
                                  await playRadioStation(
                                    radioRoute: RadioRoute.stationList,
                                    context: context,
                                    index: currentRadioIndex,
                                    radioStationCountryList:
                                        currentRadioStationCountryList,
                                  );
                                  if (context.mounted) {
                                    streamRecorder.startRecording(
                                      streamUrl: currentRadioIndexUrl,
                                      context: context,
                                    );
                                  }
                                } else {
                                  if (context.mounted) {
                                    streamRecorder.startRecording(
                                      streamUrl: currentRadioIndexUrl,
                                      context: context,
                                    );
                                  }
                                }
                              }
                            }
                          }
                        } else {
                          // Hide Radio Mini Player
                          hideMiniRadioPlayerNotifier(true);

                          showModalBottomSheet<void>(
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              // Close bottom sheet when the purchase was successfully complete
                              IAPService().onPurchaseSuccess = () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                                purchaseAndRestoreProVersionSnackBar(
                                  context: context,
                                  text: AppLocalizations.of(
                                    context,
                                  )!.purchase_status,
                                  message: AppLocalizations.of(
                                    context,
                                  )!.purchase_completed_successfully,
                                );
                              };

                              // Close bottom sheet when the purchase was restored successfully
                              IAPService().onRestoreSuccess = () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                                purchaseAndRestoreProVersionSnackBar(
                                  context: context,
                                  text: AppLocalizations.of(
                                    context,
                                  )!.purchase_status,
                                  message: AppLocalizations.of(
                                    context,
                                  )!.purchase_restored,
                                );
                              };
                              return const BuyProVersionScreen();
                            },
                          ).whenComplete(() {
                            // Show Radio Mini Player again
                            hideMiniRadioPlayerNotifier(false);
                          });
                        }
                      },
                      icon: Image.asset(
                        "assets/img/radio/record_icon_flaticon.png",
                        width: 23,
                        height: 40,
                        color: Colors.white70,
                      ),
                    ),
                    Positioned(
                      top: 45,
                      child: StreamBuilder(
                        stream: showStreamRecordingTimerStreamController.stream,
                        builder: (context, asyncSnapshot) {
                          final showTimer = asyncSnapshot.data;

                          if (showTimer == true || streamRecorder.isRecording) {
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.red.shade600,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
                              child: StreamBuilder(
                                stream:
                                    updateStreamRecordProgressStreamController
                                        .stream,
                                builder: (context, asyncSnapshot) {
                                  return Text(
                                    streamRecorder.displayTimerProgress(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 10,
                                    ),
                                  );
                                },
                              ),
                            );
                          } else {
                            return Container();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
  }
}
