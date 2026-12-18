import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_playing_queue.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_speed_rate.dart';
import 'package:vicyos_music/app/view/bottomsheet/sleep_timer_bottomsheet.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class MainPlayerToggles extends StatelessWidget {
  const MainPlayerToggles({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Use a container for UI debugging
      // color: Colors.deepOrange,
      height: 78,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                child: Column(
                  children: [
                    SizedBox(
                      width: 45,
                      height: 45,
                      child: IconButton(
                        onPressed: () {
                          showModalBottomSheet<void>(
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return PlayingQueueBottomSheet();
                            },
                          );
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
                padding: const EdgeInsets.fromLTRB(7, 8, 9, 0),
                child: Column(
                  children: [
                    SizedBox(
                      width: 47.5,
                      height: 47.5,
                      child: StreamBuilder(
                          stream: isMediaFavoriteToggleStreamController.stream,
                          builder: (context, asyncSnapshot) {
                            return FutureBuilder(
                                future: AppDatabase.instance
                                    .isFavorite(currentMediaFullPath),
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
                                            AppLocalizations.of(context)!
                                                .removed_from_favorites,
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
                                                    currentMediaFullPath);

                                        await AppDatabase.instance
                                            .addToFavorites(
                                                mediaPathAsModel.first);
                                        isMediaFavoriteToggleNotifier();
                                        rebuildFavoriteScreenNotifier();

                                        if (context.mounted) {
                                          addedToFavoritesSnackBar(
                                            context: context,
                                            text: mediaPathAsModel.first.name,
                                            message:
                                                AppLocalizations.of(context)!
                                                    .added_to_favorites,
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
                                });
                          }),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                child: Column(
                  children: [
                    IconButton(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          backgroundColor: Colors.transparent,
                          context: context,
                          builder: (BuildContext context) {
                            return const SpeedRateBottomSheet();
                          },
                        );
                      },
                      icon: Image.asset(
                        'assets/img/speed_rate/speed-one.png',
                        width: 40,
                        height: 40,
                        color: TColor.primaryText80,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                child: Column(
                  children: [
                    IconButton(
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
                        width: 31,
                        height: 31,
                        color: TColor.primaryText80,
                      ),
                    ),
                    StreamBuilder(
                        stream: showSleepTimerPlayerScreenIconStreamController
                            .stream,
                        builder: (context, asyncSnapshot) {
                          final showSleepTimer = asyncSnapshot.data;

                          if (showSleepTimer == true || sleepTimer.isRunning) {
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
                                      style: TextStyle(
                                        fontSize: 12,
                                      ),
                                    );
                                  }),
                            );
                          } else {
                            return Container();
                          }
                        }),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(7, 11, 10, 0),
                child: Column(
                  children: [
                    StreamBuilder<void>(
                      stream: repeatModeStreamController.stream,
                      builder: (context, snapshot) {
                        return SizedBox(
                          width: audioPlayer.shuffleModeEnabled ? 46 : 44,
                          height: (currentLoopMode == CurrentLoopMode.shuffle)
                              ? 46
                              : 44,
                          child: IconButton(
                            onPressed: () {
                              repeatMode(context);
                            },
                            icon: Image.asset(
                              currentLoopModeIcon,
                              width: 30,
                              height: 30,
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
