import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class UnlockProVersion extends StatelessWidget {
  const UnlockProVersion({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
        stream: rebuildHomePageFolderListStreamController.stream,
        builder: (context, asyncSnapshot) {
          return IAPService().isPro
              ? Container()
              : Material(
                  color: Colors.transparent,
                  child: SizedBox(
                    width: deviceTypeIsTablet() ? 130 * 0.38 : 60,
                    height: deviceTypeIsTablet() ? 130 * 0.38 : 50,
                    child: IconButton(
                      splashRadius: 20,
                      iconSize: 10,
                      onPressed: () async {
                        // Show Radio Mini Player
                        hideMiniPlayerNotifier(true);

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
                                text: AppLocalizations.of(context)!
                                    .purchase_status,
                                message: AppLocalizations.of(context)!
                                    .purchase_completed_successfully,
                              );
                            };

                            // Close bottom sheet when the purchase was restored successfully
                            IAPService().onRestoreSuccess = () {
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
                            };
                            return const BuyProVersionScreen();
                          },
                        ).whenComplete(
                          () {
                            // Hide radio mini player if it is open
                            hideMiniPlayerNotifier(false);
                          },
                        );
                      },
                      icon: Image.asset(
                        "assets/img/menu/icons8-pro-64.png",
                        // color: TColor.lightGray,
                      ),
                    ),
                  ),
                );
        });
  }
}
