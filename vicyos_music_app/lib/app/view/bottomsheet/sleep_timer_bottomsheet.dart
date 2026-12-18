import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/slider_value_indicator_shape_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class SleepBottomSheet extends StatelessWidget {
  const SleepBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    double sleepTimeHours = 0;
    double sleepTimeMinutes = 0;
    setScreenOrientation();

    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.only(
        bottom: bottomNavbarHeight + 20,
        left: 10,
        right: 10,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
          bottom: Radius.circular(25),
        ),
        child: Container(
          color: TColor.bg,
          height: 305, // Adjust the height as needed
          padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Container(
                  decoration: BoxDecoration(
                    // color: Colors.grey,
                    color: Color(0xff181B2C),
                  ),
                  height: 73, // Loading enabled
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 8, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StreamBuilder(
                                  stream:
                                      sleepTimerSnackBarStreamController.stream,
                                  builder: (context, asyncSnapshot) {
                                    return Text(
                                      (sleepTimeHours.toInt() == 0 &&
                                              sleepTimeMinutes.toInt() == 0)
                                          ? AppLocalizations.of(
                                              context,
                                            )!.time_to_sleep
                                          : AppLocalizations.of(
                                              context,
                                            )!.stop_player_in,
                                      style: TextStyle(
                                        color: TColor.primaryText28.withValues(
                                          alpha: 0.84,
                                        ),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w400,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.2,
                                            ),
                                            offset: Offset(1, 1),
                                            blurRadius: 3,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(
                                  height: 30,
                                  width: 270,
                                  // color: Colors.grey,
                                  child: StreamBuilder<void>(
                                    stream: sleepTimerSnackBarStreamController
                                        .stream,
                                    builder: (context, snapshot) {
                                      if (sleepTimeHours.toInt() > 0 &&
                                          sleepTimeMinutes.toInt() == 0) {
                                        return Text(
                                          "${sleepTimeHours.toInt()} ${AppLocalizations.of(context)!.hours_plural(sleepTimeHours.toInt())}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: TColor.primaryText
                                                .withValues(alpha: 0.84),
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                            shadows: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.2,
                                                ),
                                                spreadRadius: 5,
                                                blurRadius: 8,
                                                offset: Offset(2, 4),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                      if (sleepTimeHours.toInt() == 0 &&
                                          sleepTimeMinutes.toInt() > 0) {
                                        return Text(
                                          "${sleepTimeMinutes.toInt()} ${AppLocalizations.of(context)!.minutes_plural(sleepTimeMinutes.toInt())}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: TColor.primaryText
                                                .withValues(alpha: 0.84),
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                            shadows: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.2,
                                                ),
                                                spreadRadius: 5,
                                                blurRadius: 8,
                                                offset: Offset(2, 4),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                      if (sleepTimeHours.toInt() > 0 &&
                                          sleepTimeMinutes.toInt() > 0) {
                                        return Text(
                                          "${sleepTimeHours.toInt()} ${AppLocalizations.of(context)!.hours_plural(sleepTimeHours.toInt())} ${AppLocalizations.of(context)!.and} ${sleepTimeMinutes.toInt()} ${AppLocalizations.of(context)!.minutes_plural(sleepTimeMinutes.toInt())}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: TColor.primaryText
                                                .withValues(alpha: 0.84),
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                            shadows: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.2,
                                                ),
                                                spreadRadius: 5,
                                                blurRadius: 8,
                                                offset: Offset(2, 4),
                                              ),
                                            ],
                                          ),
                                        );
                                      }
                                      return Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.set_a_timer,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: TColor.primaryText.withValues(
                                            alpha: 0.84,
                                          ),
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          shadows: [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.2,
                                              ),
                                              spreadRadius: 5,
                                              blurRadius: 8,
                                              offset: Offset(2, 4),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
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
                                          hideMiniPlayerNotifier(false);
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
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 5),
              // Content
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 23, bottom: 10),
                    child: Text(
                      AppLocalizations.of(context)!.hours,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(
                      right: 19,
                      left: 17,
                      top: 2,
                      bottom: 2,
                    ),
                    child: StreamBuilder<void>(
                      stream: sleepTimerSnackBarStreamController.stream,
                      builder: (context, snapshot) {
                        return SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            showValueIndicator:
                                ShowValueIndicator.alwaysVisible,
                            trackHeight: 5,
                            trackShape: const RoundedRectSliderTrackShape(),
                            activeTrackColor: Colors.purple.shade800,
                            inactiveTrackColor: Colors.purple.shade200,
                            thumbShape: const RoundSliderThumbShape(
                              elevation: BorderSide.strokeAlignOutside,
                              enabledThumbRadius: 11.0,
                              pressedElevation: 0.0,
                            ),
                            thumbColor: Colors.pinkAccent,
                            overlayColor: Colors.pinkAccent,
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 11,
                            ),
                            tickMarkShape: const RoundSliderTickMarkShape(),
                            activeTickMarkColor: Colors.purple.shade800,
                            inactiveTickMarkColor: Colors.purple.shade200,
                            valueIndicatorShape:
                                const CircleValueIndicatorShape(),
                            // valueIndicatorShape:
                            //     const PaddleSliderValueIndicatorShape(),
                            valueIndicatorColor: Colors.black,
                            valueIndicatorTextStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.0,
                            ),
                          ),
                          child: Slider(
                            min: 0.0,
                            max: 23.0,
                            value: sleepTimeHours,
                            divisions: 23,
                            label: '',
                            onChanged: (value) {
                              sleepTimeHours = value;

                              sleepTimerSnackBarNotifier();
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.only(left: 23, bottom: 10),
                    child: Text(
                      AppLocalizations.of(context)!.minutes,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(
                      right: 19,
                      left: 17,
                      top: 2,
                      bottom: 2,
                    ),
                    child: StreamBuilder<void>(
                      stream: sleepTimerSnackBarStreamController.stream,
                      builder: (context, snapshot) {
                        return SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            showValueIndicator:
                                ShowValueIndicator.alwaysVisible,
                            trackHeight: 5,
                            trackShape: const RoundedRectSliderTrackShape(),
                            activeTrackColor: Colors.purple.shade800,
                            inactiveTrackColor: Colors.purple.shade200,
                            thumbShape: const RoundSliderThumbShape(
                              elevation: BorderSide.strokeAlignOutside,
                              enabledThumbRadius: 11.0,
                              pressedElevation: 0.0,
                            ),
                            thumbColor: Colors.pinkAccent,
                            overlayColor: Colors.pinkAccent,
                            overlayShape: const RoundSliderOverlayShape(
                              overlayRadius: 11,
                            ),
                            tickMarkShape: const RoundSliderTickMarkShape(),
                            activeTickMarkColor: Colors.purple.shade800,
                            inactiveTickMarkColor: Colors.purple.shade200,
                            valueIndicatorShape:
                                const CircleValueIndicatorShape(),
                            valueIndicatorColor: Colors.black,
                            valueIndicatorTextStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.0,
                            ),
                          ),
                          child: Slider(
                            min: 0.0,
                            max: 59.0,
                            value: sleepTimeMinutes,
                            divisions: 59,
                            label: '',
                            onChanged: (value) {
                              sleepTimeMinutes = value;
                              sleepTimerSnackBarNotifier();
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: Text(
                      AppLocalizations.of(context)!.disable,
                      style: TextStyle(fontSize: 16),
                    ),
                    onPressed: () {
                      if (sleepTimer.isRunning) {
                        sleepTimer.reset();
                        sleepTimeHours = 0;
                        sleepTimeMinutes = 0;
                        sleepTimerSnackBarNotifier();
                        showSleepTimerPlayerScreenIconNotifier(false);
                      }
                      Navigator.pop(context, "");
                    },
                  ),
                  TextButton(
                    child: Text(
                      AppLocalizations.of(context)!.start,
                      style: TextStyle(fontSize: 16),
                    ),
                    onPressed: () async {
                      if (IAPService().isPro) {
                        if (sleepTimeHours.toInt() == 0 &&
                            sleepTimeMinutes.toInt() == 0) {
                        } else {
                          if (sleepTimer.isRunning) {
                            sleepTimer.reset();
                            sleepTimer.setTimeFromFormatted(
                              "${sleepTimeHours.toInt()}:${sleepTimeMinutes.toInt()}",
                            );

                            sleepTimer.start();
                          } else {
                            sleepTimer.setTimeFromFormatted(
                              "${sleepTimeHours.toInt()}:${sleepTimeMinutes.toInt()}",
                            );

                            sleepTimer.start();
                          }
                        }
                        Navigator.pop(context, "");
                      } else {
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
                        );
                      }
                    },
                  ),
                  SizedBox(width: 19),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
