import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/bottomsheet/radio_bottom_sheet_speed_rate.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_playing_queue.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_speed_rate.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';
import 'package:vicyos_music/app/view/bottomsheet/sleep_timer_bottomsheet.dart';
import 'package:vicyos_music/app/view/screens/tablet_main_player_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class TabletMainRadioAndMusicPlayerToggles extends StatelessWidget {
  const TabletMainRadioAndMusicPlayerToggles({super.key});

  @override
  Widget build(BuildContext context) {
    return isRadioOn
        ? SizedBox(
            // Use a container for UI debugging
            // color: Colors.deepOrange,
            height: 66,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // -----------------------------------------------------------------------------------------------------

                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 4, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 49,
                            height: 42,
                            child: IconButton(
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
                                  showModalBottomSheet<void>(
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    context: context,
                                    builder: (BuildContext context) {
                                      return const BuyProVersionScreen();
                                    },
                                  );
                                }
                              },
                              icon: Image.asset(
                                "assets/img/radio/record_icon_flaticon.png",
                                width: 40,
                                height: 40,
                                color: TColor.primaryText80,
                              ),
                            ),
                          ),
                          StreamBuilder(
                            stream:
                                showStreamRecordingTimerStreamController.stream,
                            builder: (context, asyncSnapshot) {
                              final showTimer = asyncSnapshot.data;

                              if (showTimer == true ||
                                  streamRecorder.isRecording) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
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
                                        style: TextStyle(fontSize: 12),
                                      );
                                    },
                                  ),
                                );
                              } else {
                                return Container();
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    // -----------------------------------------------------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(7, 3, 18, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 43.7,
                            height: 43.7,
                            child: StreamBuilder(
                              stream:
                                  isFavoriteRadioStationStreamController.stream,
                              builder: (context, asyncSnapshot) {
                                return FutureBuilder(
                                  future: AppDatabase.instance
                                      .isRadioStationFavorite(
                                        radioStationName:
                                            currentRadioStationName,
                                        radioStationLocation:
                                            currentRadioStationLocation,
                                      ),
                                  builder: (context, asyncSnapshot) {
                                    final isRadioStationFavorite =
                                        asyncSnapshot.data ?? false;

                                    if (isRadioStationFavorite &&
                                        radioPlayer.audioSources.isNotEmpty) {
                                      return IconButton(
                                        onPressed: () async {
                                          final radioStationName =
                                              currentRadioStationName;
                                          final radioStationLocation =
                                              currentRadioStationLocation;

                                          final result = await AppDatabase
                                              .instance
                                              .removeRadioStationFromFavorites(
                                                context: context,
                                                radioStationName:
                                                    radioStationName,
                                                radioStationLocation:
                                                    radioStationLocation,
                                              );

                                          updateRadioScreensNotifier();
                                          isFavoriteRadioStationNotifier();
                                          currentMediaNameNotifier();

                                          if (result) {
                                            if (context.mounted) {
                                              showFileDeletedMessageSnackBar(
                                                context,
                                                radioStationName,
                                                AppLocalizations.of(
                                                  context,
                                                )!.removed_from_favorites,
                                              );
                                            }
                                          }
                                        },
                                        icon: Image.asset(
                                          "assets/img/bottomsheet/remove_from_fav.png",
                                          color: TColor.primaryText80,
                                          // width: 30,
                                          // height: 30,
                                        ),
                                      );
                                    }
                                    if (!isRadioStationFavorite &&
                                        radioPlayer.audioSources.isNotEmpty) {
                                      return IconButton(
                                        onPressed: () async {
                                          // Get the AudioInfo model of the file path from db
                                          final radioStationAsModel =
                                              await returnRadioStationAsModel(
                                                radioName:
                                                    currentRadioStationName,
                                                radioLocation:
                                                    currentRadioStationLocation,
                                              );

                                          await AppDatabase.instance
                                              .addToRadioStationFavorites(
                                                radioStationAsModel!,
                                              );

                                          isFavoriteRadioStationNotifier();
                                          updateRadioScreensNotifier();

                                          if (context.mounted) {
                                            addedToFavoritesSnackBar(
                                              context: context,
                                              text: currentRadioStationName,
                                              message: AppLocalizations.of(
                                                context,
                                              )!.added_to_favorites,
                                            );
                                          }
                                        },
                                        icon: Image.asset(
                                          "assets/img/bottomsheet/add_to_fav.png",
                                          color: TColor.primaryText80,
                                          // width: 30,
                                          // height: 30,
                                        ),
                                      );
                                    }

                                    return IconButton(
                                      onPressed: () {},
                                      icon: Image.asset(
                                        "assets/img/bottomsheet/love_flaticone.png",
                                        color: TColor.primaryText80,
                                        // width: 30,
                                        // height: 30,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(5, 4, 9, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 49,
                            height: 44,
                            child: IconButton(
                              onPressed: () {
                                if (streamRecorder
                                    .allowPlaybackSpeedBottomSheetToOpen) {
                                  showModalBottomSheet<void>(
                                    backgroundColor: Colors.transparent,
                                    context: context,
                                    builder: (BuildContext context) {
                                      radioPlayerPlaybackSpeedBottomSheetTabletContext =
                                          ModalRoute.of(context);
                                      return const RadioSpeedRateBottomSheet();
                                    },
                                  ).whenComplete(() {
                                    radioPlayerPlaybackSpeedBottomSheetTabletContext =
                                        null;
                                  });
                                } else {
                                  showRadioPlaybackSpeedWarningSnackBar(
                                    context: context,
                                    text: AppLocalizations.of(
                                      context,
                                    )!.radio_stream_recording_in_progress,
                                    message: AppLocalizations.of(
                                      context,
                                    )!.stop_the_radio_stream_first,
                                  );
                                }
                              },
                              icon: Image.asset(
                                'assets/img/speed_rate/speed-one.png',
                                width: 40,
                                height: 40,
                                color: TColor.primaryText80,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 3.5, 9, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 56,
                            height: 45,
                            child: IconButton(
                              onPressed: () {
                                showModalBottomSheet<void>(
                                  backgroundColor: Colors.transparent,
                                  context: context,
                                  builder: (BuildContext context) {
                                    return const SleepBottomSheet();
                                  },
                                );
                              },
                              icon: Image.asset(
                                'assets/img/sleep/sleeping.png',
                                width: 28,
                                height: 28,
                                color: TColor.primaryText80,
                              ),
                            ),
                          ),
                          StreamBuilder(
                            stream:
                                showSleepTimerPlayerScreenIconStreamController
                                    .stream,
                            builder: (context, asyncSnapshot) {
                              final showSleepTimer = asyncSnapshot.data;

                              if (showSleepTimer == true ||
                                  sleepTimer.isRunning) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
                                  child: StreamBuilder(
                                    stream:
                                        sleepTimerPlayerScreenIconCountDownStreamController
                                            .stream,
                                    builder: (context, asyncSnapshot) {
                                      return Text(
                                        sleepTimer.formattedTime,
                                        style: TextStyle(fontSize: 12),
                                      );
                                    },
                                  ),
                                );
                              } else {
                                return Container();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 1, 8, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 52,
                            height: 47,
                            child: IconButton(
                              onPressed: () {
                                if (radioPlayer.audioSources.isNotEmpty) {
                                  if (stationHasBeenSearched) {
                                    reLoadRatioStationCurrentIndex(context);
                                  } else {
                                    playRadioStation(
                                      radioRoute: RadioRoute.values.byName(
                                        currentRadioRoute.split(".").last,
                                      ),
                                      context: context,
                                      index: currentRadioIndex,
                                      radioStationCountryList:
                                          currentRadioStationCountryList,
                                    );
                                  }
                                }
                              },
                              icon: Image.asset(
                                "assets/img/radio/reload-two-streamline-tabler.png",
                                width: 40,
                                height: 40,
                                color: TColor.primaryText80,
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
          )
        : SizedBox(
            // Use a container for UI debugging
            // color: Colors.deepOrange,
            height: 66,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 3, 13, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 43,
                            height: 43,
                            child: IconButton(
                              onPressed: () {
                                showModalBottomSheet<void>(
                                  backgroundColor: Colors.transparent,
                                  context: context,
                                  builder: (BuildContext context) {
                                    playingQueueBottomSheetTabletContext =
                                        ModalRoute.of(context);
                                    return PlayingQueueBottomSheet();
                                  },
                                ).whenComplete(() {
                                  playingQueueBottomSheetTabletContext = null;
                                });
                              },
                              icon: Image.asset(
                                "assets/img/bottomsheet/playlist.png",
                                color: TColor.primaryText80,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(7, 2, 14, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 43.7,
                            height: 43.7,
                            child: StreamBuilder(
                              stream:
                                  isMediaFavoriteToggleStreamController.stream,
                              builder: (context, asyncSnapshot) {
                                return FutureBuilder(
                                  future: AppDatabase.instance.isFavorite(
                                    currentMediaFullPath,
                                  ),
                                  builder: (context, asyncSnapshot) {

                                    final isMediaFavorite =
                                        asyncSnapshot.data ?? false;

                                    if (isMediaFavorite &&
                                        audioPlayer.audioSources.isNotEmpty) {
                                      return IconButton(
                                        onPressed: () async {
                                          await AppDatabase.instance
                                              .removeFromFavorites(
                                                context: context,
                                                mediaPath: currentMediaFullPath,
                                              );

                                          isMediaFavoriteToggleNotifier();
                                          rebuildFavoriteScreenNotifier();

                                          if (context.mounted) {
                                            showFileDeletedMessageSnackBar(
                                              context,
                                              mediaName(currentMediaFullPath),
                                              AppLocalizations.of(
                                                context,
                                              )!.removed_from_favorites,
                                            );
                                          }
                                        },
                                        icon: Image.asset(
                                          "assets/img/bottomsheet/remove_from_fav.png",
                                          color: TColor.primaryText80,
                                          // width: 30,
                                          // height: 30,
                                        ),
                                      );
                                    }
                                    if (!isMediaFavorite &&
                                        audioPlayer.audioSources.isNotEmpty) {
                                      return IconButton(
                                        onPressed: () async {
                                          // Get the AudioInfo model of the file path from db
                                          final mediaPathAsModel =
                                              await AppDatabase.instance
                                                  .returnMediaPathAsModel(
                                                    currentMediaFullPath,
                                                  );

                                          await AppDatabase.instance
                                              .addToFavorites(
                                                mediaPathAsModel.first,
                                              );
                                          isMediaFavoriteToggleNotifier();
                                          rebuildFavoriteScreenNotifier();

                                          if (context.mounted) {
                                            addedToFavoritesSnackBar(
                                              context: context,
                                              text: mediaPathAsModel.first.name,
                                              message: AppLocalizations.of(
                                                context,
                                              )!.added_to_favorites,
                                            );
                                          }
                                        },
                                        icon: Image.asset(
                                          "assets/img/bottomsheet/add_to_fav.png",
                                          color: TColor.primaryText80,
                                          // width: 30,
                                          // height: 30,
                                        ),
                                      );
                                    }

                                    return IconButton(
                                      onPressed: () {},
                                      icon: Image.asset(
                                        "assets/img/bottomsheet/love_flaticone.png",
                                        color: TColor.primaryText80,
                                        // width: 30,
                                        // height: 30,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(5, 4, 9, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 49,
                            height: 44,
                            child: IconButton(
                              onPressed: () {
                                showModalBottomSheet<void>(
                                  backgroundColor: Colors.transparent,
                                  context: context,
                                  builder: (BuildContext context) {
                                    audioPlayerPlaybackSpeedBottomSheetTabletContext =
                                        ModalRoute.of(context);
                                    return const SpeedRateBottomSheet();
                                  },
                                ).whenComplete(() {
                                  audioPlayerPlaybackSpeedBottomSheetTabletContext =
                                      null;
                                });
                              },
                              icon: Image.asset(
                                'assets/img/speed_rate/speed-one.png',
                                width: 40,
                                height: 40,
                                color: TColor.primaryText80,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 49,
                            height: 42,
                            child: IconButton(
                              onPressed: () {
                                showModalBottomSheet<void>(
                                  backgroundColor: Colors.transparent,
                                  context: context,
                                  builder: (BuildContext context) {
                                    return const SleepBottomSheet();
                                  },
                                );
                              },
                              icon: Image.asset(
                                'assets/img/sleep/sleeping.png',
                                width: 28,
                                height: 28,
                                color: TColor.primaryText80,
                              ),
                            ),
                          ),
                          StreamBuilder(
                            stream:
                                showSleepTimerPlayerScreenIconStreamController
                                    .stream,
                            builder: (context, asyncSnapshot) {
                              final showSleepTimer = asyncSnapshot.data;

                              if (showSleepTimer == true ||
                                  sleepTimer.isRunning) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: EdgeInsets.fromLTRB(5, 0, 5, 0),
                                  child: StreamBuilder(
                                    stream:
                                        sleepTimerPlayerScreenIconCountDownStreamController
                                            .stream,
                                    builder: (context, asyncSnapshot) {
                                      return Text(
                                        sleepTimer.formattedTime,
                                        style: TextStyle(fontSize: 12),
                                      );
                                    },
                                  ),
                                );
                              } else {
                                return Container();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 5, 8, 0),
                      child: Column(
                        children: [
                          StreamBuilder<void>(
                            stream: repeatModeStreamController.stream,
                            builder: (context, snapshot) {
                              return SizedBox(
                                width: audioPlayer.shuffleModeEnabled ? 45 : 45,
                                height:
                                    (currentLoopMode == CurrentLoopMode.shuffle)
                                    ? 44
                                    : 40,
                                child: IconButton(
                                  onPressed: () {
                                    repeatMode(context);
                                  },
                                  icon: Image.asset(
                                    currentLoopModeIcon,
                                    width: 26,
                                    height: 26,
                                    color: TColor.primaryText80,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
  }
}
