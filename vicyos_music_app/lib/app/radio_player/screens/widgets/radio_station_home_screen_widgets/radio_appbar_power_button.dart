import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/open_radio_screen_button_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/listview_widgets/radio_station_listview.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RadioAppbarPowerButton extends StatelessWidget {
  const RadioAppbarPowerButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: 45,
        height: 45,
        child: IconButton(
          splashRadius: 20,
          iconSize: 10,
          icon: StreamBuilder<void>(
            stream: updateRadioScreensStreamController.stream,
            builder: (context, snapshot) {
              return Image.asset(
                "assets/img/radio/power_btn_300p.png",
                color: radioStationBtn,
              );
            },
          ),
          onPressed: () async {
            if (IAPService().isPro) {
              if (isRadioOn) {
                if (streamRecorder.isRecording) {
                  streamRecorder.stopRecording();
                  showRadioPlaybackSpeedWarningSnackBar(
                    context: context,
                    text: AppLocalizations.of(context)!.radio_recording,
                    message: AppLocalizations.of(
                      context,
                    )!.radio_recording_saved_successfully,
                  );
                }

                await turnOffRadioStation();

                // Turn the radio tab animation off to avoid animation all the time a new radio is played
                useRadioTabScrollAnimation = false;
              } else {
                // Turn on the radio animation when the radio is turned on by pressing the power button
                useRadioTabScrollAnimation = true;

                // Set the last radio station tab
                lastRadioStationTab = currentRadioStationTab;

                // Only scroll to the current playing station when the user clicks on the power button
                scrollToCurrentStation.value = true;

                // Restore radio State, otherwise...
                // Play the radio station based on the user's country
                await AppDatabase.instance.radioRestoreState(context);
              }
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
                      text: AppLocalizations.of(context)!.purchase_status,
                      message: AppLocalizations.of(
                        context,
                      )!.purchase_completed_successfully,
                    );

                    // Turn on radio station
                    if (IAPService().isPro) {
                      // Turn on the radio animation when the radio is turned on by pressing the power button
                      useRadioTabScrollAnimation = true;

                      // Set the last radio station tab
                      lastRadioStationTab = currentRadioStationTab;

                      // Restore radio State, otherwise...
                      // Play the radio station based on the user's country
                      await AppDatabase.instance.radioRestoreState(context);
                    }
                  };

                  // Close bottom sheet when the purchase was restored successfully
                  IAPService().onRestoreSuccess = () async {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }

                    purchaseAndRestoreProVersionSnackBar(
                      context: context,
                      text: AppLocalizations.of(context)!.purchase_status,
                      message: AppLocalizations.of(context)!.purchase_restored,
                    );

                    // Turn on radio station
                    if (IAPService().isPro) {
                      // Turn on the radio animation when the radio is turned on by pressing the power button
                      useRadioTabScrollAnimation = true;

                      // Set the last radio station tab
                      lastRadioStationTab = currentRadioStationTab;

                      // Restore radio State, otherwise...
                      // Play the radio station based on the user's country
                      await AppDatabase.instance.radioRestoreState(context);
                    }
                  };
                  return const BuyProVersionScreen();
                },
              ).whenComplete(() {
                // Hide radio mini player if it is open
                hideMiniRadioPlayerNotifier(false);
              });
            }
          },
        ),
      ),
    );
  }
}
