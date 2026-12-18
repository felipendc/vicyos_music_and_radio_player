
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottomsheet_delete_song_confirmation.dart';
import 'package:vicyos_music/app/view/bottomsheet/playlist_bottomsheets/bottom_sheet_add_song_to_playlist.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';


class MediaSelectionInfoMoreBottomSheet extends StatelessWidget {
  final bool isMediaFavorite;

  final bool isFromFavoriteScreen;
  final bool isFromPlaylistMediaScreen;
  final bool isFromMediaScreen;
  final String audioRoute;
  final String? playListName;
  final int? playlistMediaIndex;
  final Set<MediaInfo> selectedItems;

  const MediaSelectionInfoMoreBottomSheet({
    super.key,
    required this.isFromFavoriteScreen,
    required this.audioRoute,
    required this.isFromPlaylistMediaScreen,
    this.playListName,
    this.playlistMediaIndex,
    required this.selectedItems,
    required this.isMediaFavorite,
    required this.isFromMediaScreen,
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
        height: 480, // Adjust the height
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
                height: 73, // Loading enabled
                child: Column(
                  // mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 8, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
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
                                    // fontWeight: FontWeight.w400,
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
                                ),
                                SizedBox(
                                  height: 30,
                                  width: 270,
                                  // color: Colors.grey,
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.choose_an_option,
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
                              ],
                            ),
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
            Expanded(
              child: Container(
                color: TColor.bg,
                child: ListView(
                  children: [
                    if (isFromPlaylistMediaScreen)
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: SizedBox(
                              width: 54,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 11),
                                child: ImageIcon(
                                  AssetImage(
                                    "assets/img/bottomsheet/remove_song_flaticon.png",
                                  ),
                                  color: TColor.focus,
                                  size: 33,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(
                              context,
                            )!.remove_from_this_playlist,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            Set<MediaInfo> selectedItemsTemp = {};

                            // For each media in listOfMediaModel,
                            // remove them from the favorite screen and form the
                            // current playlist.
                            for (MediaInfo media in selectedItems) {
                              selectedItemsTemp.add(media);

                              await AppDatabase.instance
                                  .removeMediaFromPlaylist(
                                playlistName: playListName!,
                                mediaPath: media.path,
                                context: context,
                              );
                            }

                            if (context.mounted) {
                              showFileDeletedMessageSnackBar(
                                context,
                                (selectedItems.length == 1)
                                    ? selectedItems.first.name
                                    : AppLocalizations.of(
                                  context,
                                )!.song_plural(selectedItems.length),
                                AppLocalizations.of(
                                  context,
                                )!.removed_from_the_playlist_plural(
                                  selectedItems.length,
                                ),
                              );
                            }

                            //------------------------------------------
                            for (MediaInfo media in selectedItemsTemp) {
                              selectedItemsFromMultiselectionScreen.remove(
                                media,
                              );
                              mediaModelListGlobal.remove(media);

                              // Rebuild the top Container and the listview only
                              rebuildMultiSelectionScreenNotifier(
                                FetchingMedia.done,
                              );
                            }
                            //-----------------------------------------

                            rebuildPlaylistScreenNotifier();
                            rebuildMediaListScreenNotifier();

                            if (context.mounted) {
                              Navigator.pop(context, "");
                            }
                          },
                        ),
                      ),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            width: 54,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 11),
                              child: ImageIcon(
                                AssetImage(
                                  "assets/img/bottomsheet/add_to_playlist_flaticon.png",
                                ),
                                color: TColor.focus,
                                size: 29,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.add_to_a_playlist,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          Navigator.pop(context, "hide_bottom_player");

                          if (context.mounted) {
                            await showModalBottomSheet<String>(
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (BuildContext context) {
                                return AddMediaToPlaylistBottomSheet(
                                  mediaModels: selectedItems,
                                );
                              },
                            );
                          }
                        },
                      ),
                    ),

                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            width: 54,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 11),
                              child: ImageIcon(
                                AssetImage(
                                  "assets/img/bottom_player/skip_next.png",
                                ),
                                color: TColor.focus,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.add_to_play_next,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () {
                          addToPlayNext(
                            playNextFilePath: selectedItems,
                            context: context,
                            audioRoute: audioRoute,
                          );

                          Navigator.pop(context);

                          showAddedToPlaylistSnackBar(
                            context,
                            "Media",
                            (selectedItems.length == 1)
                                ? mediaName(selectedItems.first.path)
                                : AppLocalizations.of(
                              context,
                            )!.song_plural(selectedItems.length),
                            AppLocalizations.of(
                              context,
                            )!.added_to_play_next_plural(selectedItems.length),
                          );
                        },
                      ),
                    ),

                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            width: 54,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 11),
                              child: ImageIcon(
                                AssetImage(
                                  "assets/img/bottomsheet/play_queue_flaticon.png",
                                ),
                                color: TColor.focus,
                                size: 32,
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

                          await addMediaToPlaylist(
                            context: context,
                            mediaPath: selectedItems,
                            audioRoute: audioRoute,
                          );

                          // Get the current playlist index
                          playbackQueueLength = audioPlayer.audioSources.length;
                          rebuildPlaybackQueueLengthNotifier();
                        },
                      ),
                    ),
                    SizedBox(height: 10),
                    const Divider(
                      color: Colors.white12,
                      indent: 60,
                      endIndent: 10,
                      height: 1,
                    ),
                    SizedBox(height: 10),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            width: 54,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 11),
                              child: ImageIcon(
                                AssetImage("assets/img/bottomsheet/share.png"),
                                color: TColor.focus,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.share,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          Navigator.pop(context);
                          await sharingFiles(selectedItems, context);
                        },
                      ),
                    ),
                    if (isFromFavoriteScreen)
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: SizedBox(
                              width: 54,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 11),
                                child: ImageIcon(
                                  AssetImage(
                                    "assets/img/bottomsheet/love_flaticone.png",
                                  ),
                                  color: TColor.focus,
                                  size: 29,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context)!.remove_from_favorites,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            Navigator.pop(context);

                            rebuildMultiSelectionScreenNotifier(
                              FetchingMedia.fetching,
                            );

                            Set<MediaInfo> selectedItemsTemp = {};

                            for (MediaInfo media in selectedItems) {
                              selectedItemsTemp.add(media);

                              await AppDatabase.instance.removeFromFavorites(
                                context: context,
                                mediaPath: media.path,
                              );
                            }

                            rebuildMultiSelectionScreenNotifier(
                              FetchingMedia.done,
                            );

                            if (context.mounted) {
                              showFileDeletedMessageSnackBar(
                                context,
                                (selectedItems.length == 1)
                                    ? selectedItems.first.name
                                    : AppLocalizations.of(
                                  context,
                                )!.song_plural(selectedItems.length),
                                AppLocalizations.of(
                                  context,
                                )!.removed_from_the_favorite_plural(
                                  selectedItems.length,
                                ),
                              );
                            }

                            //------------------------------------------
                            for (MediaInfo media in selectedItemsTemp) {
                              selectedItemsFromMultiselectionScreen.remove(
                                media,
                              );
                              mediaModelListGlobal.remove(media);

                              // Rebuild the top Container and the listview only
                              rebuildMultiSelectionScreenNotifier(
                                FetchingMedia.done,
                              );
                            }
                            //-----------------------------------------
                            rebuildFavoriteScreenNotifier();
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          },
                        ),
                      ),
                    if (!isFromFavoriteScreen)
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: SizedBox(
                              width: 54,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 11),
                                child: ImageIcon(
                                  AssetImage(
                                    "assets/img/bottomsheet/add_to_fav.png",
                                  ),
                                  color: TColor.focus,
                                  size: 29,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context)!.add_to_favorites,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            Navigator.pop(context);

                            rebuildMultiSelectionScreenNotifier(
                              FetchingMedia.fetching,
                            );

                            for (MediaInfo media in selectedItems) {
                              await AppDatabase.instance.addToFavorites(media);
                            }

                            rebuildMultiSelectionScreenNotifier(
                              FetchingMedia.done,
                            );

                            if (context.mounted) {
                              addedToAPlaylistSnackBar(
                                context: context,
                                text: (selectedItems.length == 1)
                                    ? selectedItems.first.name
                                    : AppLocalizations.of(
                                  context,
                                )!.song_plural(selectedItems.length),
                                message: AppLocalizations.of(context)!
                                    .added_successfully_plural(
                                  selectedItems.length,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    SizedBox(height: 10),
                    const Divider(
                      color: Colors.white12,
                      indent: 60,
                      endIndent: 10,
                      height: 1,
                    ),
                    SizedBox(height: 10),

                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            width: 54,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 11),
                              child: Icon(
                                Icons.music_off_outlined,
                                color: TColor.focus,
                                size: 35,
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
                          rebuildMultiSelectionScreenNotifier(
                            FetchingMedia.fetching,
                          );
                          Navigator.pop(context);
                          final List<MediaInfo> selectedItemsTemp = [];
                          int selectedItemsTempCounter = 0;

                          for (MediaInfo item in selectedItems) {
                            selectedItemsTemp.add(item);
                            selectedItemsTempCounter++;
                          }

                          for (MediaInfo media in selectedItemsTemp) {
                            // Add to blocklist
                            await AppDatabase.instance.addBlocked(media.path);
                            await AppDatabase.instance.deleteMediaPath(
                              media.path,
                            );

                            // Remove media from the persist playlist state
                            await AppDatabase.instance
                                .removeMusicFromPersistPlaylist(
                              targetPath: media.path,
                            );

                            // Remove from the selectedItemsFromMultiselectionScreen
                            selectedItemsFromMultiselectionScreen.remove(media);

                            // Remove from the Multiselection screen listview
                            mediaModelListGlobal.remove(media);
                          }

                          // Fetch the media folders
                          await startSyncingMediaFiles(
                            isFromMediaWatcherListener: false,
                          );

                          // Rebuild Multiselection Screen
                          rebuildMultiSelectionScreenNotifier(
                            FetchingMedia.done,
                          );

                          if (context.mounted) {
                            itemsRemovedFromBlacklistSnackBar(
                              context: context,
                              text: AppLocalizations.of(
                                context,
                              )!.item_plural(selectedItemsTempCounter),
                              message: AppLocalizations.of(context)!
                                  .added_to_blocklist_plural(
                                selectedItemsTempCounter,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 10),
                    const Divider(
                      color: Colors.white12,
                      indent: 60,
                      endIndent: 10,
                      height: 1,
                    ),
                    SizedBox(height: 10),
                    Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            width: 54,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 11),
                              child: ImageIcon(
                                AssetImage(
                                  "assets/img/menu/delete_outlined.png",
                                ),
                                color: TColor.focus,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.delete_from_device,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          await showModalBottomSheet<String>(
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return DeleteMediaConfirmationDialog(
                                mediaPath: selectedItems,
                              );
                            },
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ),
                    // ---------------------------------------------------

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