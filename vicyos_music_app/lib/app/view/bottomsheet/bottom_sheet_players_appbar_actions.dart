import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_remove_from_blacklist.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_rename_media.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottomsheet_delete_song_confirmation.dart';
import 'package:vicyos_music/app/view/bottomsheet/playlist_bottomsheets/bottom_sheet_add_song_to_playlist.dart';
import 'package:vicyos_music/app/view/bottomsheet/widgets/texts/bottom_sheet_title_and_subtitle.dart';
import 'package:vicyos_music/app/view/screens/home_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class PlayerPreviewAppBarActionsBottomSheet extends StatelessWidget {
  final bool mediaIsFavorite;
  final dynamic fullFilePath;
  final String audioRoute;
  final String mediaType;

  const PlayerPreviewAppBarActionsBottomSheet({
    super.key,
    required this.fullFilePath,
    required this.audioRoute,
    required this.mediaIsFavorite,
    required this.mediaType,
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
        height: 430 /*365*/, // Adjust the height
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
                          BottomSheetTitleAndSubtitle(
                            title: AppLocalizations.of(context)!.song_name,
                            subtitle: folderName(fullFilePath),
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
                          List<MediaInfo> mediaModel = await AppDatabase
                              .instance
                              .returnMediaPathAsModel(fullFilePath);
                          if (context.mounted) {
                            Navigator.pop(context, "hide_bottom_player");
                          }

                          hideMiniPlayerNotifier(true);

                          if (context.mounted) {
                            final result = await showModalBottomSheet<String>(
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              context: context,
                              builder: (BuildContext context) {
                                return AddMediaToPlaylistBottomSheet(
                                  mediaModels: mediaModel.first,
                                );
                              },
                            );

                            if (result == "hide_bottom_player") {
                              hideMiniPlayerNotifier(true);
                            } else {
                              hideMiniPlayerNotifier(false);
                            }
                          }
                        },
                      ),
                    ),
                    if (isMediaPreviewBottomSheetOpen)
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
                                  size: 37,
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
                              playNextFilePath: fullFilePath,
                              context: context,
                              audioRoute: audioRoute,
                            );
                            Navigator.pop(context);
                            showAddedToPlaylistSnackBar(
                              context,
                              "Media",
                              mediaName(fullFilePath),
                              AppLocalizations.of(context)!.added_to_play_next,
                            );
                          },
                        ),
                      ),
                    if (isMediaPreviewBottomSheetOpen)
                      (mediaIsFavorite)
                          ? Material(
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
                                          "assets/img/bottomsheet/remove_from_fav.png",
                                        ),
                                        color: TColor.focus,
                                        size: 29,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.remove_from_favorites,
                                  style: bottomSheetTextStyles,
                                ),
                                contentPadding: const EdgeInsets.fromLTRB(
                                  0,
                                  4,
                                  0,
                                  4,
                                ),
                                onTap: () async {
                                  Navigator.pop(context);

                                  await AppDatabase.instance
                                      .removeFromFavorites(
                                        context: context,
                                        mediaPath: fullFilePath,
                                      );
                                  rebuildFavoriteScreenNotifier();

                                  if (context.mounted) {
                                    showFileDeletedMessageSnackBar(
                                      context,
                                      mediaName(fullFilePath),
                                      AppLocalizations.of(
                                        context,
                                      )!.removed_from_favorites,
                                    );
                                  }
                                },
                              ),
                            )
                          : Material(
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
                                  AppLocalizations.of(
                                    context,
                                  )!.add_to_favorites,
                                  style: bottomSheetTextStyles,
                                ),
                                contentPadding: const EdgeInsets.fromLTRB(
                                  0,
                                  4,
                                  0,
                                  4,
                                ),
                                onTap: () async {
                                  Navigator.pop(context);

                                  // Get the AudioInfo model of the file path from db
                                  final mediaPathAsModel = await AppDatabase
                                      .instance
                                      .returnMediaPathAsModel(fullFilePath);

                                  await AppDatabase.instance.addToFavorites(
                                    mediaPathAsModel.first,
                                  );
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
                              ),
                            ),
                    const SizedBox(height: 10),
                    const Divider(
                      color: Colors.white12,
                      indent: 74,
                      endIndent: 10,
                      height: 1,
                    ),
                    const SizedBox(height: 10),
                    if (mainPlayerIsOpen)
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
                                  Icons.edit,
                                  color: TColor.focus,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context)!.rename,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            Navigator.pop(context);

                            final List<MediaInfo> mediaFullPath = [];
                            if (fullFilePath is String) {
                              // Get the AudioInfo model of the file path from db
                              final mediaPathAsModel = await AppDatabase
                                  .instance
                                  .returnMediaPathAsModel(fullFilePath);

                              mediaFullPath.add(mediaPathAsModel.first);
                            } else {
                              mediaFullPath.add(fullFilePath.first);
                            }

                            if (context.mounted) {
                              showModalBottomSheet<String>(
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                context: context,
                                builder: (BuildContext context) {
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: MediaQuery.of(
                                        context,
                                      ).viewInsets.bottom,
                                    ),
                                    child: RenameMediaBottomSheet(
                                      mediaModel: mediaFullPath.first,
                                    ),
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
                          await sharingFiles(fullFilePath, context);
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
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            width: 54,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 11),
                              child: Icon(
                                Icons.music_off_outlined,
                                color: TColor.focus,
                                size: 34,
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
                          Navigator.pop(
                            context,
                            "close_song_preview_bottom_sheet",
                          );

                          await AppDatabase.instance.addBlocked(fullFilePath);
                          await AppDatabase.instance.deleteMediaPath(
                            fullFilePath,
                          );

                          // Remove media from the persist playlist state
                          await AppDatabase.instance
                              .removeMusicFromPersistPlaylist(
                                targetPath: fullFilePath,
                              );

                          // Fetch the media folders
                          initSyncMediaFiles(isFromMediaWatcherListener: true);

                          // Rebuild Screens
                          rebuildFavoriteScreenNotifier();
                          rebuildMediaListScreenNotifier();
                          rebuildPlaylistScreenNotifier();
                          rebuildHomePageFolderListNotifier(FetchingMedia.done);

                          if (context.mounted) {
                            showMediaAddedToBlocklistSnackBar(
                              context: context,
                              mediaName: mediaName(fullFilePath),
                              mediaType: mediaType,
                              message: AppLocalizations.of(
                                context,
                              )!.added_to_blocklist,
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
                              child: Icon(
                                Icons.block,
                                color: TColor.focus,
                                size: 32,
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
                                mediaPath: fullFilePath,
                              );
                            },
                          );

                          // if (result == "close_song_preview_bottom_sheet") {
                          //   if (context.mounted) {
                          //     Navigator.pop(
                          //       context,
                          //       "close_song_preview_bottom_sheet",
                          //     );
                          //   }
                          // } else {
                          //   if (context.mounted) {
                          //     Navigator.pop(context);
                          //   }
                          // }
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
