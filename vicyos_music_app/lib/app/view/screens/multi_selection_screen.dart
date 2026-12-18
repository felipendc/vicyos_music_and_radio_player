import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/aura_avatar_animations_widget.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_player_preview_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/view/bottomsheet/about/bottomsheet_about.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_song_selection_info_more.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

String currentMediaPreview = "";

class MultiSelectionScreen extends StatelessWidget {
  final String? playlistName;
  final bool isFavoriteScreen;
  final bool isMediaScreen;
  final bool isPlaylistScreen;
  final List<MediaInfo> mediaModelList;
  final String audioRoute;

  const MultiSelectionScreen({
    super.key,
    required this.isFavoriteScreen,
    required this.isMediaScreen,
    required this.isPlaylistScreen,
    required this.mediaModelList,
    required this.audioRoute,
    this.playlistName,
  });

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Clear all the media from the selectedItems and mediaModelListGlobal lists
    // to avoid overload of unwanted files!
    selectedItemsFromMultiselectionScreen = {};
    mediaModelListGlobal = [];

    // Make a copy of this list to manipulate the listview screen state
    mediaModelListGlobal = mediaModelList;

    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    bool selectAllItems = false;

    var media = MediaQuery.sizeOf(context);

    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 13.0),
              child: Container(
                decoration: BoxDecoration(
                  // color: Colors.grey,
                  color: Color(0xff181B2C),
                ),
                // height: deviceTypeIsTablet() ? 135 : 130, // Loading enabled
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
                              SizedBox(
                                height: 30,
                                width: 200,
                                // color: Colors.grey,
                                child: Text(
                                  AppLocalizations.of(context)!.select_files,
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
                                ),
                              ),
                              SizedBox(
                                width: 190,
                                child: StreamBuilder(
                                  stream:
                                      rebuildMultiSelectionScreenStreamController
                                          .stream,
                                  builder: (context, asyncSnapshot) {
                                    return Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.total_of_songs_selected(
                                        selectedItemsFromMultiselectionScreen
                                            .length,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                              ),
                            ],
                          ),
                          Row(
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
                                      Navigator.pop(context);
                                    },
                                    icon: Image.asset(
                                      "assets/img/menu/arrow_back_ios.png",
                                      color: TColor.lightGray,
                                    ),
                                  ),
                                ),
                              ),
                              Material(
                                color: Colors.transparent,
                                child: SizedBox(
                                  width: 45,
                                  height: 45,
                                  child: IconButton(
                                    splashRadius: 20,
                                    iconSize: 10,
                                    onPressed: () {
                                      selectAllItems = !selectAllItems;

                                      if (selectAllItems == true) {
                                        selectedItemsFromMultiselectionScreen
                                            .addAll(mediaModelListGlobal);
                                        rebuildMultiSelectionScreenNotifier(
                                          FetchingMedia.done,
                                        );
                                      } else {
                                        selectedItemsFromMultiselectionScreen
                                            .clear();
                                        rebuildMultiSelectionScreenNotifier(
                                          FetchingMedia.done,
                                        );
                                      }
                                    },
                                    icon: Icon(
                                      Icons.select_all_rounded,
                                      color: TColor.lightGray,
                                      size: 26,
                                    ),

                                    // Image.asset(
                                    //   "assets/img/menu/menu_open.png",
                                    //   color: TColor.lightGray,
                                    // ),
                                  ),
                                ),
                              ),
                              // About App
                              Padding(
                                padding: const EdgeInsets.fromLTRB(9, 0, 8, 0),
                                child: GestureDetector(
                                  onTap: () {
                                    showModalBottomSheet<void>(
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      context: context,
                                      builder: (BuildContext context) {
                                        return const AboutAppBottomSheet();
                                      },
                                    );
                                  },
                                  child: RotatingAuraAvatar(media: media),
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

            Expanded(
              child: StreamBuilder<FetchingMedia>(
                stream: rebuildMultiSelectionScreenStreamController.stream,
                builder: (context, asyncSnapshot) {
                  final FetchingMedia screenToDisplay =
                      asyncSnapshot.data ?? FetchingMedia.nullValue;

                  return (screenToDisplay == FetchingMedia.fetching)
                      ? Center(
                          child: LoadingAnimationWidget.staggeredDotsWave(
                            size: 40,
                          ),
                        )
                      : StreamBuilder<void>(
                          stream:
                              flutterSoundPlayerOnMediaChangeStreamController
                                  .stream,
                          builder: (context, snapshot) {
                            return ListView.builder(
                              itemExtent: 67,
                              padding: const EdgeInsets.only(bottom: 112),
                              itemCount: mediaModelListGlobal.length,
                              itemBuilder: (context, index) {
                                final media = mediaModelListGlobal[index];
                                return GestureDetector(
                                  child: ListTile(
                                    key: ValueKey(media.path),
                                    leading: (media.path == currentMediaPreview)
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              top: 10.0,
                                              left: 5.0,
                                              bottom: 10.0,
                                            ),
                                            child: SizedBox(
                                              height: 27,
                                              width: 30,
                                              child:
                                                  VisualizerFlutterSoundPlayerPreview(
                                                    barCount: 6,
                                                    colors: [
                                                      TColor.focus,
                                                      TColor.secondaryEnd,
                                                      TColor.focusStart,
                                                      Colors.blue[900]!,
                                                    ],
                                                    duration: const [
                                                      900,
                                                      700,
                                                      600,
                                                      800,
                                                      500,
                                                    ],
                                                  ),
                                            ),
                                          )
                                        : (media.mediaType == "video")
                                        ? Image.asset(
                                            "assets/img/media_icons/movie_56dp.png",
                                            width: 36,
                                            height: 36,
                                            color: TColor.focus,
                                          )
                                        : Icon(
                                            Icons.music_note_rounded,
                                            color: TColor.focus,
                                            size: 36,
                                          ),
                                    title: Text(
                                      media.name,
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: TColor.lightGray,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Text(
                                      "${media.size} • ${media.extension.toUpperCase()} • ${media.duration}",
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: TColor.secondaryText,
                                        fontSize: 15,
                                      ),
                                    ),
                                    trailing: SizedBox(
                                      height:
                                          (selectedItemsFromMultiselectionScreen
                                              .contains(media))
                                          ? 38
                                          : 35,
                                      width: 48,
                                      child: IconButton(
                                        splashRadius: 24,
                                        iconSize: 20,
                                        icon:
                                            (selectedItemsFromMultiselectionScreen
                                                .contains(media))
                                            ? Image.asset(
                                                "assets/img/bottomsheet/checked_box_flaticon.png",
                                                color: Colors.green,
                                              )
                                            : Image.asset(
                                                "assets/img/bottomsheet/unchecked_box_flaticon.png",
                                                color: TColor.lightGray,
                                              ),
                                        onPressed: () async {
                                          if (selectedItemsFromMultiselectionScreen
                                              .contains(media)) {
                                            selectedItemsFromMultiselectionScreen
                                                .remove(media);
                                          } else {
                                            selectedItemsFromMultiselectionScreen
                                                .add(media);
                                          }
                                          rebuildMultiSelectionScreenNotifier(
                                            FetchingMedia.done,
                                          );
                                        },
                                      ),
                                    ),
                                    onTap: () async {
                                      if (radioPlayer.playing) {
                                        radioPlayOrPause(
                                          context: context,
                                          radioStationCountryList:
                                              currentRadioStationCountryList,
                                        );
                                      }

                                      if (audioPlayerWasPlaying) {
                                        await audioPlayer.pause();
                                      }

                                      if (audioPlayer.playing) {
                                        await audioPlayer.pause();
                                      }

                                      ///////// CONTROLLING THE PREVIEW PLAYER //////
                                      // flutterSoundPlayer for the multi screen song preview.
                                      // It's faster!

                                      if (currentMediaPreview != media.path) {
                                        currentMediaPreview = media.path;
                                        flutterSoundPlayerOnMediaChangeNotifier();

                                        await flutterSoundPlayer.startPlayer(
                                          fromURI: media.path,
                                          whenFinished: () {
                                            currentMediaPreview = "";
                                          },
                                        );
                                      } else {
                                        if (flutterSoundPlayer.isPlaying) {
                                          await flutterSoundPlayer
                                              .pausePlayer();
                                        } else {
                                          await flutterSoundPlayer
                                              .resumePlayer();
                                        }
                                      }
                                      //////////////////////////////////////////////
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        );
                },
              ),
            ),

            ///////////////////
            Divider(
              color: Colors.white12,
              indent: 25,
              endIndent: 25,
              height: 2,
            ),
            SizedBox(
              height: 90,
              // color: Colors.white24,
              child: Center(
                child: TextButton(
                  onPressed: () async {
                    if (selectedItemsFromMultiselectionScreen.isEmpty) {
                      selectSomethingFirstSnackBar(
                        context: context,
                        text: AppLocalizations.of(context)!.zero_songs_selected,
                        message: AppLocalizations.of(
                          context,
                        )!.select_something_first,
                      );
                    } else {
                      hideMiniPlayerNotifier(true);

                      showModalBottomSheet<String>(
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        context: context,
                        builder: (BuildContext context) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(context).viewInsets.bottom,
                            ),
                            child: MediaSelectionInfoMoreBottomSheet(
                              playListName: playlistName,
                              isFromMediaScreen: isMediaScreen,
                              isFromPlaylistMediaScreen: isPlaylistScreen,
                              isMediaFavorite: isFavoriteScreen,
                              isFromFavoriteScreen: isFavoriteScreen,
                              audioRoute: audioRoute,
                              selectedItems:
                                  selectedItemsFromMultiselectionScreen,
                            ),
                          );
                        },
                      );
                    }
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 10,
                      bottom: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.what_to_do,
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
