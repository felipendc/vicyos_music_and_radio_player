import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/navigation_animation/main_player_navigation_animation.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_remove_from_blacklist.dart';
import 'package:vicyos_music/app/view/bottomsheet/widgets/texts/bottom_sheet_title_and_subtitle.dart';
import 'package:vicyos_music/app/view/screens/home_screen.dart';
import 'package:vicyos_music/app/view/screens/main_player_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class FolderToPlaylistBottomSheet extends StatelessWidget {
  final String folderName;
  final String folderPath;
  final int folderIndex;
  final List<MediaInfo> folderMediaList;

  const FolderToPlaylistBottomSheet({
    super.key,
    required this.folderName,
    required this.folderPath,
    required this.folderIndex,
    required this.folderMediaList,
  });

  @override
  Widget build(BuildContext context) {
    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom + 2;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(25),
        bottom: Radius.circular(0),
      ),
      child: Container(
        color: TColor.bg,
        height: audioPlayer.audioSources.isNotEmpty
            ? 400
            : 345, // Adjust the height as needed
        padding: EdgeInsets.fromLTRB(0, 5, 0, bottomNavbarHeight),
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
                height: 68, // Loading enabled
                child: Column(
                  // mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 8, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BottomSheetTitleAndSubtitle(
                            title: AppLocalizations.of(context)!.folder_name,
                            subtitle: folderName,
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
                                        Navigator.pop(context);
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

            // Content
            Expanded(
              child: Container(
                color: TColor.bg,
                child: ListView(
                  children: [
                    if (audioPlayer.audioSources.isNotEmpty)
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: SizedBox(
                              width: 56,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.create_new_folder_outlined,
                                  color: TColor.focus,
                                  size: 38,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context)!.add_to_queue,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            Navigator.pop(context);
                            addFolderToPlaylist(
                              currentFolder: folderMediaList,
                              context: context,
                              audioRoute: NavigationButtons.music.toString(),
                            );

                            showAddedToPlaylistSnackBar(
                              context,
                              "Folder",
                              folderName,
                              AppLocalizations.of(context)!.added_to_queue,
                            );
                          },
                        ),
                      ),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: SizedBox(
                            width: 56,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.queue_music_rounded,
                                color: TColor.focus,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(
                            context,
                          )!.play_all_the_songs_from_this_folder,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          mainPlayerIsOpen = true;
                          Navigator.pop(context);
                          setFolderAsPlaylist(
                            currentFolder: folderMediaList,
                            currentIndex: 0,
                            context: context,
                            audioRoute: NavigationButtons.music.toString(),
                          );

                          if (deviceTypeIsTablet()) {
                            showAddedToPlaylistSnackBar(
                              context,
                              "Folder",
                              folderName,
                              AppLocalizations.of(
                                context,
                              )!.playing_all_the_songs_from_this_folder,
                            );
                          }

                          if (deviceTypeIsSmartphone()) {
                            Navigator.push(
                              context,
                              mainPlayerSlideUpDownTransition(MainPlayerView()),
                            ).whenComplete(() {
                              if (mainPlayerIsOpen) {
                                mainPlayerIsOpen = false;
                              }
                              hideMiniPlayerNotifier(false);
                            });
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 10),
                    const Divider(
                      color: Colors.white12,
                      indent: 74,
                      endIndent: 10,
                      height: 1,
                    ),
                    SizedBox(height: 10),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: SizedBox(
                            width: 56,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.folder_off_outlined,
                                color: TColor.focus,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.add_to_blocklist,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          rebuildHomePageFolderListNotifier(
                            FetchingMedia.fetching,
                          );
                          Navigator.pop(context);

                          await AppDatabase.instance.addBlocked(folderPath);
                          await AppDatabase.instance.removeFolderFromDB(
                            folderPath,
                          );

                          // Remove all the media from this folder in the persist playlist state
                          await AppDatabase.instance
                              .removeFolderFromPersistPlaylist(
                                folderPath: folderPath,
                              );

                          // Fetch the media folders
                          initSyncMediaFiles(isFromMediaWatcherListener: true);

                          // Rebuild Screens
                          rebuildFavoriteScreenNotifier();
                          rebuildMediaListScreenNotifier();
                          rebuildPlaylistScreenNotifier();

                          if (context.mounted) {
                            showFolderAddedToBlocklistSnackBar(
                              context,
                              folderName,
                              AppLocalizations.of(context)!.added_to_blocklist,
                            );
                          }
                        },
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: SizedBox(
                            width: 56,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                Icons.block,
                                color: TColor.focus,
                                size: 38,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.show_blocklist,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          if (context.mounted) {
                            final result = await showModalBottomSheet<String>(
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (BuildContext context) {
                                return RemoveFromBlacklistBottomSheet(
                                  showLoadingScreen: false,
                                );
                              },
                            );

                            if (result == "close") {
                              if (context.mounted) {
                                Navigator.pop(context, "close");
                              }
                            }
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
