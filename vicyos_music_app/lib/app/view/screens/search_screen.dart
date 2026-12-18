import 'dart:async';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/icons/listview_trailing_favorites_toggle.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_widget.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_song_info_more.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottomsheet_song_preview.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

List<MediaInfo> searchMediaFromDataBase = [];

class SearchScreen extends StatelessWidget {
  final MediaTypeFilter mediaType;
  const SearchScreen({super.key, required this.mediaType});

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    TextEditingController searchBoxController = TextEditingController();
    FocusNode searchBarKeyboardFocusNode = FocusNode();
    // Ensure the search runs only once

    Timer? debounce;

    void onTextChanged(String text) {
      // If there is a previous timer, cancel it to avoid multiple concurrent searches
      debounce?.cancel();

      String trimmedText = text.trim();

      if (trimmedText.isEmpty) {
        searchMediaFromDataBase.clear();
        isSearchingMediaNotifier(Searching.none);
        isSearchTypingNotifier(false);
        return;
      }

      // Create a new timer that will execute the search after 800ms
      // This will fix the issue where the function returns wrong results
      //  This is because the function didn't even had time to clear the
      //  searchMediaFromDataBase
      debounce = Timer(Duration(milliseconds: 800), () async {
        searchMediaFromDataBase.clear();

        isSearchTypingNotifier(true);

        searchMediaFromDataBase = await AppDatabase.instance.searchMedia(
          query: trimmedText,
          mediaTypeFilter: mediaType,
        );
      });
    }

    void clearSearch() {
      searchBoxController.clear();
      searchMediaFromDataBase.clear();
      isSearchingMediaNotifier(Searching.none);
      isSearchTypingNotifier(false);
      searchMediaFromDataBase.clear();
    }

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
        title: TextField(
          textAlignVertical: TextAlignVertical.center,
          controller: searchBoxController,
          focusNode: searchBarKeyboardFocusNode,
          // Linking the FocusNode to the TextField
          onChanged: onTextChanged,
          // Detects text changes
          style: const TextStyle(
            color: Colors.white,
            letterSpacing: 0.2,
            fontFamily: "RobotoRegular",
            // fontWeight: FontWeight.w400,
            fontVariations: [
              FontVariation('wdth', 100),
              FontVariation('wght', 500),
            ],
          ),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.search_with_ellipsis,
            hintStyle: const TextStyle(
              letterSpacing: 0.2,
              color: Colors.white60,
              fontFamily: "RobotoRegular",
              // fontWeight: FontWeight.w400,
              fontVariations: [
                FontVariation('wdth', 100),
                FontVariation('wght', 485),
              ],
            ),
            filled: true,
            fillColor: const Color(0xff24273A),
            // TextField background color
            contentPadding: const EdgeInsets.only(
              left: 16,
              right: 48,
              top: 12,
              bottom: 12,
            ),
            // Padding adjustment
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14), // 30
              borderSide: BorderSide.none,
            ),
            suffixIcon: StreamBuilder<bool>(
              stream: isSearchTypingStreamController.stream,
              builder: (context, snapshot) {
                bool isNowTyping = snapshot.data ?? false;
                if (isNowTyping == true) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      right: 8,
                    ), // Small space for the icon
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed:
                          clearSearch, // Clears the text when "X" is pressed
                    ),
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.only(
                      right: 8,
                    ), // Small space for the icon
                    child: const Icon(
                      Icons.search,
                      color: Colors.white70,
                    ), // Search icon when empty
                  );
                }
              },
            ),
          ),
        ),
      ),
      body: StreamBuilder<Searching>(
        stream: isSearchingMediaStreamController.stream,
        builder: (context, snapshot) {
          final isSearching = snapshot.data;
          if (isSearching == Searching.searching) {
            return Column(
              children: [
                const SizedBox(height: 20),
                Center(
                  child: LoadingAnimationWidget.staggeredDotsWave(size: 40),
                ),
                Text(AppLocalizations.of(context)!.just_a_sec),
              ],
            );
          } else if (isSearching == Searching.finished) {
            return StreamBuilder<void>(
              stream: currentMediaNameStreamController.stream,
              builder: (context, snapshot) {
                return Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: ListView.builder(
                    itemExtent: 67,
                    padding: const EdgeInsets.only(bottom: 112),
                    itemCount: searchMediaFromDataBase.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onLongPress: () async {
                          if (audioPlayer.playerState.playing) {
                            audioPlayerWasPlaying = true;
                          } else {
                            audioPlayerWasPlaying = false;
                          }
                          isMediaPreviewBottomSheetOpen = true;
                          hideMiniPlayerNotifier(true);

                          final result =
                              await showModalBottomSheet<String>(
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                context: context,
                                builder: (BuildContext context) {
                                  return MediaPreviewBottomSheet(
                                    mediaModel: searchMediaFromDataBase[index],
                                    audioRoute: NavigationButtons.music
                                        .toString(),
                                    mediaType: searchMediaFromDataBase[index]
                                        .mediaType,
                                  );
                                },
                              ).whenComplete(() {
                                isMediaPreviewBottomSheetOpen = false;

                                // "When the bottom sheet is closed, send a signal to show the mini player again."
                                hideMiniPlayerNotifier(false);
                                audioPlayerPreview.stop();
                                audioPlayerPreview.release();

                                if (audioPlayerWasPlaying) {
                                  Future.microtask(() async {
                                    // Play media if radio station is turned off
                                    if (!isRadioOn) {
                                      await audioPlayer.play();
                                    }
                                  });
                                }

                                Future.microtask(() async {
                                  if (playAfterClosingPlayersPreview) {
                                    // Play media if radio station is turned off
                                    if (!isRadioOn) {
                                      await audioPlayer.play();
                                    }
                                    playAfterClosingPlayersPreview = false;
                                  }
                                });
                              });

                          if (result == "close_song_preview_bottom_sheet") {
                            searchMediaFromDataBase.clear();
                            isSearchingMediaNotifier(Searching.nothingFound);
                          } else {
                            // Do not close the Player Preview bottom sheet
                          }
                        },
                        child: ListTile(
                          key: ValueKey(searchMediaFromDataBase[index].path),
                          leading:
                              (searchMediaFromDataBase[index].path ==
                                  currentMediaFullPath)
                              ? Padding(
                                  padding: const EdgeInsets.only(
                                    top: 10.0,
                                    left: 5.0,
                                    bottom: 10.0,
                                  ),
                                  child: SizedBox(
                                    height: 27,
                                    width: 30,
                                    child: MusicVisualizer(barCount: 6),
                                  ),
                                )
                              : (searchMediaFromDataBase[index].mediaType ==
                                    "video")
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
                            searchMediaFromDataBase[index].name,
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
                            "${searchMediaFromDataBase[index].size} • ${searchMediaFromDataBase[index].extension.toUpperCase()} • ${searchMediaFromDataBase[index].duration}",
                            textAlign: TextAlign.start,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: TColor.secondaryText,
                              fontSize: 15,
                            ),
                          ),
                          trailing: Row(
                            // As I'm adding a row in the listview trailing, I need to set the mainAxisSize to minimum
                            // to avoid errors by breaking the layout.
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              ListviewFavoriteMediaToggle(
                                mediaPath: searchMediaFromDataBase[index].path,
                              ),
                              IconButton(
                                splashRadius: 24,
                                iconSize: 20,
                                icon: Image.asset(
                                  "assets/img/menu/more_vert.png",
                                  color: TColor.lightGray,
                                ),
                                onPressed: () async {
                                  final mediaIsFavorite = await AppDatabase
                                      .instance
                                      .isFavorite(
                                        searchMediaFromDataBase[index].path,
                                      );
                                  hideMiniPlayerNotifier(true);

                                  if (context.mounted) {
                                    final result =
                                        await showModalBottomSheet<String>(
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          context: context,
                                          builder: (BuildContext context) {
                                            return MediaInfoMoreBottomSheet(
                                              listOfMediaModel:
                                                  searchMediaFromDataBase,
                                              isFromMediaScreen: true,
                                              mediaIsFavorite: mediaIsFavorite,
                                              isFromPlaylistMediaScreen: false,
                                              mediaModel:
                                                  searchMediaFromDataBase[index],
                                              isFromFavoriteScreen: false,
                                              audioRoute: NavigationButtons
                                                  .music
                                                  .toString(),
                                            );
                                          },
                                        ).whenComplete(() {
                                          if (context.mounted) {
                                            if (!Navigator.canPop(context)) {
                                            } else {}
                                          }
                                        });

                                    if (result ==
                                        "close_song_preview_bottom_sheet") {
                                      searchMediaFromDataBase.clear();
                                      isSearchingMediaNotifier(
                                        Searching.nothingFound,
                                      );
                                    }
                                    if (result == "hide_bottom_player") {
                                      // Hide radio mini player if it is open
                                      hideMiniPlayerNotifier(true);
                                    } else {
                                      // "When the bottom sheet is closed, send a signal to show the mini player again."
                                      hideMiniPlayerNotifier(false);
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            setFolderAsPlaylist(
                              currentFolder: searchMediaFromDataBase,
                              currentIndex: index,
                              context: context,
                              audioRoute: NavigationButtons.music.toString(),
                            );
                            // debugPrint(
                            //     "MEDIA DIRECTORY: ${getCurrentMediaParentFolder(currentMediaFullPath)}");
                            // debugPrint(
                            //     'Tapped on ${(searchMediaFromDataBase[index].path)}');
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            );
          } else if (isSearching == Searching.nothingFound) {
            return Column(
              children: [
                SizedBox(height: 20),
                Center(
                  child: Text(
                    AppLocalizations.of(context)!.no_search_results,
                    style: TextStyle(color: Colors.white),
                  ),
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
