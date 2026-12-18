import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/heartbeat_effect_timer.dart';
import 'package:vicyos_music/app/radio_player/widgets/music_visualizer_demo.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/view/bottomsheet/About/text_components.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/looping_timer.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class BuyProVersionScreen extends StatelessWidget {
  const BuyProVersionScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();
    var media = MediaQuery.sizeOf(context);
    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom;

    final heartBeatEffectDemo = HeartbeatEffectTimer(isDemo: true);
    heartBeatEffectDemo.start();

    final tenSecHybridTimer = ThirtySecondsIncrementDecrementTimer();
    final updateColorTimer = UpdateColorTimer();
    return Padding(
      padding: const EdgeInsets.only(bottom: 0, left: 0, right: 0),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
          // bottom: Radius.circular(25),
        ),
        child: Container(
          color: TColor.bg,
          height: media.height * 0.7, //208, // Adjust the height as needed
          padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  // color: Colors.grey,
                  color: Color(0xff181B2C),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 8, 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!
                                            .vicyos_music_pro,
                                        style: TextStyle(
                                          color: TColor.primaryText28
                                              .withValues(alpha: 0.84),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.2),
                                              offset: Offset(1, 1),
                                              blurRadius: 3,
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 5),
                                      Image.asset(
                                        "assets/img/menu/crown_56dp.png",
                                        color: TColor.lightGray,
                                        height: 17,
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 30,
                                    // color: Colors.grey,
                                    child: Text(
                                      AppLocalizations.of(context)!
                                          .extra_features,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: TColor.primaryText
                                            .withValues(alpha: 0.84),
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        shadows: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.2),
                                            spreadRadius: 5,
                                            blurRadius: 8,
                                            offset: Offset(2, 4),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                // Close
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      Material(
                                        color: Colors.transparent,
                                        child: SizedBox(
                                          width: 35,
                                          height: 35,
                                          child: IconButton(
                                            splashRadius: 20,
                                            iconSize: 10,
                                            onPressed: () async {
                                              Navigator.pop(context, "");
                                            },
                                            icon: Image.asset(
                                              "assets/img/menu/close.png",
                                              color: TColor.lightGray,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Expanded(
                child: ScrollbarTheme(
                  data: ScrollbarThemeData(
                    thumbColor: WidgetStateProperty.all(
                      TColor.primaryText28.withValues(alpha: 0.5),
                    ),
                    trackColor: WidgetStateProperty.all(
                      TColor.bg.withValues(alpha: 0.2),
                    ),
                    thickness: WidgetStateProperty.all(6),
                    radius: const Radius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 0.0),
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(25, 10, 21, 25),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.pro_features_title,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: TColor.primaryText,
                              ),
                            ),
                            const SizedBox(height: 10),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Image.asset(
                                  width: 32,
                                  height: 32,
                                  "assets/img/radio/radio_icon.png",
                                  color: TColor.focus,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_1,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: StreamBuilder(
                                    stream: heartBeatEffectIAPStreamController
                                        .stream,
                                    builder: (context, asyncSnapshot) {
                                      return Center(
                                        child: Icon(
                                          Icons.favorite_border_rounded,
                                          size: heartBeatEffectDemo.heartSize,
                                          color: heartBeatEffectDemo
                                              .heartBeatColor,
                                        ),
                                      );
                                    }),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_16,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Image.asset(
                                  "assets/img/radio/record_icon_flaticon.png",
                                  width: 32,
                                  height: 37,
                                  color: TColor.focus,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_2,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Column(
                                  children: [
                                    Image.asset(
                                      'assets/img/sleep/sleeping.png',
                                      width: 31,
                                      height: 39,
                                      color: TColor.focus,
                                    ),
                                    SizedBox(height: 3),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
                                      child: StreamBuilder(
                                          stream:
                                              tenSecLoopStreamController.stream,
                                          builder: (context, asyncSnapshot) {
                                            return Text(
                                              tenSecHybridTimer.timeDecrement,
                                              style: TextStyle(
                                                fontSize: 11,
                                              ),
                                            );
                                          }),
                                    ),
                                  ],
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_3,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Column(
                                  children: [
                                    Image.asset(
                                      "assets/img/radio/record_icon_flaticon.png",
                                      width: 32,
                                      height: 37,
                                      color: TColor.focus,
                                    ),
                                    SizedBox(height: 5),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
                                      child: StreamBuilder(
                                          stream:
                                              tenSecLoopStreamController.stream,
                                          builder: (context, asyncSnapshot) {
                                            return Text(
                                              tenSecHybridTimer.timeIncrement,
                                              style: TextStyle(
                                                fontSize: 11,
                                              ),
                                            );
                                          }),
                                    ),
                                  ],
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_4,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 0.6),
                                      child: Image.asset(
                                        width: 32,
                                        height: 32,
                                        "assets/img/radio/radio_icon.png",
                                        color: TColor.focus,
                                      ),
                                    ),
                                    LoadingAnimationWidget.progressiveDots(
                                      color: TColor.focus, // Colors.green,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_5,
                            ),
                            StreamBuilder(
                                stream:
                                    animateRadioPowerButtonDemoStreamController
                                        .stream,
                                builder: (context, asyncSnapshot) {
                                  return iconAndText(
                                    icon: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Image.asset(
                                        "assets/img/radio/power_btn_300p.png",
                                        color: updateColorTimer.isTurnedOn
                                            ? Colors.green
                                            : Color(0xFFFF0F7B),
                                      ),
                                    ),
                                    text: AppLocalizations.of(context)!
                                        .pro_features_15,
                                  );
                                }),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: SizedBox(
                                  height: 27,
                                  width: 30,
                                  child: MusicVisualizerDemo(
                                    isPlaying: true,
                                    barCount: 6,
                                  ),
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_12,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: SizedBox(
                                  height: 27,
                                  width: 30,
                                  child: MusicVisualizerDemo(
                                    isPlaying: false,
                                    barCount: 6,
                                  ),
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_13,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 15.0),
                                child: LoadingAnimationWidget.inkDrop(
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 22,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_14,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Image.asset(
                                  height: 36,
                                  // width: 50,
                                  "assets/img/radio/antenna-bars-5-streamline.png",
                                  color: TColor.green,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_7,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Image.asset(
                                  height: 36,
                                  // width: 50,
                                  "assets/img/radio/antenna-bars-off-streamline-tabler.png",
                                  color: TColor.org,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_8,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Image.asset(
                                  "assets/img/speed_rate/speed-fast.png",
                                  width: 38,
                                  // height: 34,
                                  color: TColor.focus,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_9,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Image.asset(
                                  "assets/img/bottomsheet/check_flaticon.png",
                                  width: 34,
                                  // height: 34,
                                  color: TColor.focus,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_10,
                            ),
                            iconAndText(
                              icon: Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Image.asset(
                                  "assets/img/snackbar/processing_files_flaticon.png",
                                  width: 30,
                                  height: 34,
                                  color: TColor.focus,
                                ),
                              ),
                              text:
                                  AppLocalizations.of(context)!.pro_features_11,
                            ),
                            const SizedBox(height: 40),
                            Text(
                              AppLocalizations.of(context)!
                                  .purchase_details_title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: TColor.primaryText,
                              ),
                            ),
                            const SizedBox(height: 11),
                            purchaseDetailsIconAndText(
                              icon: Icon(
                                Icons.redeem,
                                color: TColor.focus,
                                size: 27,
                              ),
                              text: AppLocalizations.of(context)!
                                  .purchase_details_1,
                            ),
                            purchaseDetailsIconAndText(
                              icon: Icon(
                                Icons.shopping_cart_checkout,
                                color: TColor.focus,
                                size: 30,
                              ),
                              text: AppLocalizations.of(context)!
                                  .purchase_details_2,
                            ),
                            const SizedBox(height: 40),
                            Text(
                              AppLocalizations.of(context)!
                                  .restore_purchase_title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: TColor.primaryText,
                              ),
                            ),
                            const SizedBox(height: 14),
                            bulletText(
                              AppLocalizations.of(context)!.restore_purchase_1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Divider(
                    color: Colors.white12,
                    indent: 25,
                    endIndent: 25,
                    height: 2,
                  ),
                  SizedBox(
                    height: 12,
                  ),
                  SizedBox(
                    height: 60,
                    // color: Colors.white24,
                    child: Center(
                      child: TextButton(
                        onPressed: () async {
                          await IAPService().buy();
                        },
                        style: TextButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                          padding: EdgeInsets.only(
                              left: 20, right: 20, top: 10, bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.unlock_pro_version,
                          style: TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    child: Text(
                      AppLocalizations.of(context)!.restore_pro_version,
                      style: TextStyle(
                        fontSize: 16,
                        color: TColor.lightGray,
                      ),
                    ),
                    onPressed: () async {
                      await IAPService().restore();
                    },
                  ),
                  SizedBox(height: bottomNavbarHeight + 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
