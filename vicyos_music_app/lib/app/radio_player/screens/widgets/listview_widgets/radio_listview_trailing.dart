import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RadioListviewTrailing extends StatelessWidget {
  final RadioStationInfo radioStation;
  const RadioListviewTrailing({super.key, required this.radioStation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5),
      child: Row(
        // As I'm adding a row in the listview trailing, I need to set the mainAxisSize to minimum
        // to avoid errors by breaking the layout.
        mainAxisSize: MainAxisSize.min,

        children: [
          StreamBuilder(
            stream: isFavoriteRadioStationStreamController.stream,
            builder: (context, asyncSnapshot) {
              return FutureBuilder(
                future: AppDatabase.instance.isRadioStationFavorite(
                  radioStationName: radioStation.radioStationName,
                  radioStationLocation: radioStation.radioStationLocation,
                ),
                builder: (context, asyncSnapshot) {
                  final isRadioStationFavorite = asyncSnapshot.data ?? false;

                  if (isRadioStationFavorite) {
                    return Material(
                      color: Colors.transparent,
                      child: IconButton(
                        color: TColor.focus /*Color(0xffea4c89)*/,
                        padding: EdgeInsets.zero,
                        splashRadius: 20,
                        iconSize: 22,
                        icon: Icon(Icons.favorite),
                        onPressed: () async {
                          final result = await AppDatabase.instance
                              .removeRadioStationFromFavorites(
                                context: context,
                                radioStationName: radioStation.radioStationName,
                                radioStationLocation:
                                    radioStation.radioStationLocation,
                              );

                          // Update screens
                          updateRadioScreensNotifier();
                          isFavoriteRadioStationNotifier();
                          currentMediaNameNotifier();

                          if (result) {
                            if (context.mounted) {
                              showFileDeletedMessageSnackBar(
                                context,
                                radioStation.radioStationName,
                                AppLocalizations.of(
                                  context,
                                )!.removed_from_favorites,
                              );
                            }
                          }
                        },
                      ),
                    );
                  } else if (!isRadioStationFavorite) {
                    return Material(
                      color: Colors.transparent,
                      child: IconButton(
                        color: Color.fromARGB(255, 153, 156, 174),
                        padding: EdgeInsets.zero,
                        splashRadius: 20,
                        iconSize: 22,
                        icon: Icon(Icons.favorite_border_rounded),
                        onPressed: () async {
                          // Get the AudioInfo model of the file path from db
                          final radioStationAsModel =
                              await returnRadioStationAsModel(
                                radioName: radioStation.radioStationName,
                                radioLocation:
                                    radioStation.radioStationLocation,
                              );

                          await AppDatabase.instance.addToRadioStationFavorites(
                            radioStationAsModel!,
                          );

                          // Update screens
                          updateRadioScreensNotifier();
                          isFavoriteRadioStationNotifier();

                          if (context.mounted) {
                            addedToFavoritesSnackBar(
                              context: context,
                              text: radioStation.radioStationName,
                              message: AppLocalizations.of(
                                context,
                              )!.added_to_favorites,
                            );
                          }
                        },
                      ),
                    );
                  } else {
                    return Material(
                      color: Colors.transparent,
                      child: IconButton(
                        color: Color.fromARGB(255, 153, 156, 174),
                        padding: EdgeInsets.zero,
                        splashRadius: 20,
                        iconSize: 22,
                        icon: Icon(Icons.favorite_border_rounded),
                        onPressed: null,
                      ),
                    );
                  }
                },
              );
            },
          ),
          (radioStation.radioStationId == currentRadioStationID)
              ? StreamBuilder<PlayerState>(
                  stream: radioPlayer.playerStateStream,
                  builder: (context, snapshot) {
                    final playerState = snapshot.data;
                    final processingState = playerState?.processingState;
                    final playing = playerState?.playing;

                    if (processingState == ProcessingState.loading ||
                        processingState == ProcessingState.buffering) {
                      return SizedBox(
                        width: 30,
                        height: 30,
                        child: Center(
                          child: LoadingAnimationWidget.inkDrop(
                            color: Theme.of(context).colorScheme.primary,
                            size: 18,
                          ),
                        ),
                      );
                    } else if (playing != true && isRadioPaused == false) {
                      return Image.asset(
                        height: 30,
                        width: 30,
                        "assets/img/radio/antenna-bars-5-streamline.png",
                        color: TColor.lightGray,
                      );
                    } else if (processingState != ProcessingState.completed ||
                        playing == true ||
                        isRadioPaused) {
                      return Image.asset(
                        height: 30,
                        width: 30,
                        "assets/img/radio/antenna-bars-5-streamline.png",
                        color: Colors.green,
                      );
                    } else {
                      return (radioStation.radioStationStatus ==
                              RadioStationConnectionStatus.error)
                          ? Image.asset(
                              height: 30,
                              width: 30,
                              "assets/img/radio/antenna-bars-off-streamline-tabler.png",
                              color: TColor.org,
                            )
                          : Image.asset(
                              height: 30,
                              width: 30,
                              "assets/img/radio/antenna-bars-5-streamline.png",
                              color: TColor.lightGray,
                            );
                    }
                  },
                )
              : (radioStation.radioStationStatus ==
                    RadioStationConnectionStatus.error)
              ? Image.asset(
                  height: 30,
                  width: 30,
                  "assets/img/radio/antenna-bars-off-streamline-tabler.png",
                  color: TColor.org,
                )
              : Image.asset(
                  height: 30,
                  width: 30,
                  "assets/img/radio/antenna-bars-5-streamline.png",
                  color: TColor.lightGray,
                ),
        ],
      ),
    );
  }
}
