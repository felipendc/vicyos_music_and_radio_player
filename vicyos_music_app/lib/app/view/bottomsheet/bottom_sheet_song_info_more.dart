import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_remove_from_blacklist.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_rename_media.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottomsheet_delete_song_confirmation.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottomsheet_song_preview.dart';
import 'package:vicyos_music/app/view/bottomsheet/playlist_bottomsheets/bottom_sheet_add_song_to_playlist.dart';
import 'package:vicyos_music/app/view/bottomsheet/widgets/texts/bottom_sheet_title_and_subtitle.dart';
import 'package:vicyos_music/app/view/screens/home_screen.dart';
import 'package:vicyos_music/app/view/screens/multi_selection_screen.dart';
import 'package:vicyos_music/app/view/screens/reorder_songs/favorite_song_screen_reorder.dart';
import 'package:vicyos_music/app/view/screens/reorder_songs/playlist_songs_reorder.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class MediaInfoMoreBottomSheet extends StatelessWidget {
  final int? playlistModelPositionIndex;
  final bool mediaIsFavorite;
  final MediaInfo mediaModel;
  final bool isFromFavoriteScreen;
  final bool isFromPlaylistMediaScreen;
  final bool isFromMediaScreen;
  final String audioRoute;
  final String? playListName;
  final int? playlistMediaIndex;
  final List<MediaInfo>? listOfMediaModel;
  final List<Playlists>? playlistModel;

  const MediaInfoMoreBottomSheet({
    super.key,
    required this.mediaModel,
    required this.isFromFavoriteScreen,
    required this.audioRoute,
    required this.isFromPlaylistMediaScreen,
    this.playListName,
    this.playlistMediaIndex,
    this.listOfMediaModel,
    required this.mediaIsFavorite,
    required this.isFromMediaScreen,
    this.playlistModel,
    this.playlistModelPositionIndex,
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
                          BottomSheetTitleAndSubtitle(
                            title: mediaModel.mediaType == "video"
                                ? AppLocalizations.of(context)!.video_name
                                : AppLocalizations.of(context)!.song_name,
                            subtitle: mediaName(mediaModel.path),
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
                              child: Icon(
                                Icons.select_all_rounded,
                                color: TColor.focusSecondary,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.multiple_selection,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          // Check if audioPlayer was currently playing a media
                          if (audioPlayer.playerState.playing) {
                            audioPlayerWasPlaying = true;
                          } else {
                            audioPlayerWasPlaying = false;
                          }

                          Navigator.pop(context, "hide_bottom_player");

                          // Hide radio mini player if it is open
                          hideMiniRadioPlayerNotifier(true);

                          isMultiSelectionScreenOpen = true;
                          final result =
                              await Navigator.push(
                                context,
                                slideRightLeftTransition(
                                  MultiSelectionScreen(
                                    playlistName: playListName,
                                    audioRoute: audioRoute,
                                    mediaModelList: listOfMediaModel!,
                                    isFavoriteScreen: isFromFavoriteScreen,
                                    isPlaylistScreen: isFromPlaylistMediaScreen,
                                    isMediaScreen: isFromMediaScreen,
                                  ),
                                ),
                              ).whenComplete(() async {
                                isMultiSelectionScreenOpen = false;
                                currentMediaPreview = "";

                                Future.microtask(() async {
                                  if (playAfterClosingPlayersPreview) {
                                    // Play media only if the radio station is turned off
                                    if (!isRadioOn) {
                                      await audioPlayer.play();
                                    }
                                    playAfterClosingPlayersPreview = false;
                                  }
                                  rebuildMediaListScreenNotifier();
                                });
                              });

                          if (result == "hide_bottom_player") {
                            // Hide radio mini player if it is open
                            hideMiniRadioPlayerNotifier(true);

                            await flutterSoundPlayer.stopPlayer();

                            if (audioPlayerWasPlaying) {
                              Future.microtask(() async {
                                // Play media only if the radio station is turned off
                                if (!isRadioOn) {
                                  await audioPlayer.play();
                                }
                              });
                            }

                            if (isRadioOn && isRadioPaused) {
                              radioPlayer.play();
                            }
                          } else {
                            await flutterSoundPlayer.stopPlayer();

                            if (audioPlayerWasPlaying) {
                              Future.microtask(() async {
                                // Play media only if the radio station is turned off
                                if (!isRadioOn) {
                                  await audioPlayer.play();
                                }
                              });
                            }

                            if (isRadioOn && isRadioPaused) {
                              radioPlayer.play();
                            }

                            // "When the bottom sheet is closed, send a signal to show the mini player again."
                            hideMiniPlayerNotifier(false);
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
                                  "assets/img/bottomsheet/sound_sampler.png",
                                ),
                                color: TColor.focus,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          mediaModel.mediaType == "video"
                              ? capitalizeFirst(
                                  AppLocalizations.of(context)!.video_preview,
                                )
                              : capitalizeFirst(
                                  AppLocalizations.of(context)!.song_preview,
                                ),
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          if (audioPlayer.playerState.playing) {
                            audioPlayerWasPlaying = true;
                          } else {
                            audioPlayerWasPlaying = false;
                          }
                          isMediaPreviewBottomSheetOpen = true;

                          hideMiniPlayerNotifier(true);

                          Navigator.pop(context);

                          showModalBottomSheet<String>(
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return MediaPreviewBottomSheet(
                                mediaModel: mediaModel,
                                audioRoute: audioRoute,
                                mediaType: mediaModel.mediaType,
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
                            if (context.mounted) {
                              Navigator.pop(context);
                            }

                            if (isRadioOn && isRadioPaused) {
                              radioPlayer.play();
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
                          Navigator.pop(context, "hide_bottom_player");

                          showModalBottomSheet<String>(
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return RenameMediaBottomSheet(
                                mediaModel: mediaModel,
                              );
                            },
                          ).whenComplete(() {
                            hideMiniPlayerNotifier(false);
                          });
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
                          await sharingFiles(mediaModel.path, context);

                          hideMiniPlayerNotifier(false);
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
                                child: Icon(
                                  Icons.reorder_sharp,
                                  color: TColor.focusSecondary,
                                  size: 30,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context)!.reorder_songs,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            // Check if audioPlayer was currently playing a media
                            if (audioPlayer.playerState.playing) {
                              audioPlayerWasPlaying = true;
                            } else {
                              audioPlayerWasPlaying = false;
                            }

                            Navigator.pop(context, "");

                            final result = await Navigator.push(
                              context,
                              slideRightLeftTransition(
                                FavoriteMediaScreenReorder(),
                              ),
                            );

                            if (result == "hide_bottom_player") {
                              audioPlayerPreview.stop();
                              audioPlayerPreview.release();

                              if (audioPlayerWasPlaying) {
                                Future.microtask(() async {
                                  // Play media only if the radio station is turned off
                                  if (!isRadioOn) {
                                    await audioPlayer.play();
                                  }
                                });
                              }

                              if (isRadioOn && isRadioPaused) {
                                radioPlayer.play();
                              }
                            } else {
                              audioPlayerPreview.stop();
                              audioPlayerPreview.release();

                              if (audioPlayerWasPlaying) {
                                Future.microtask(() async {
                                  // Play media only if the radio station is turned off
                                  if (!isRadioOn) {
                                    await audioPlayer.play();
                                  }
                                });
                              }

                              if (isRadioOn && isRadioPaused) {
                                radioPlayer.play();
                              }
                            }
                          },
                        ),
                      ),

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
                                child: Icon(
                                  Icons.reorder_sharp,
                                  color: TColor.focusSecondary,
                                  size: 30,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context)!.reorder_songs,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            // Check if audioPlayer was currently playing a media
                            if (audioPlayer.playerState.playing) {
                              audioPlayerWasPlaying = true;
                            } else {
                              audioPlayerWasPlaying = false;
                            }

                            Navigator.pop(context, "");

                            final result = await Navigator.push(
                              context,
                              slideRightLeftTransition(
                                PlaylistMediaReorder(
                                  playlistModel: playlistModel!,
                                  playlistModelIndex:
                                      playlistModelPositionIndex!,
                                ),
                              ),
                            );

                            if (result == "hide_bottom_player") {
                              audioPlayerPreview.stop();
                              audioPlayerPreview.release();

                              if (audioPlayerWasPlaying) {
                                Future.microtask(() async {
                                  // Play media only if the radio station is turned off
                                  if (!isRadioOn) {
                                    await audioPlayer.play();
                                  }
                                });
                              }

                              if (isRadioOn && isRadioPaused) {
                                radioPlayer.play();
                              }
                            } else {
                              audioPlayerPreview.stop();
                              audioPlayerPreview.release();

                              if (audioPlayerWasPlaying) {
                                Future.microtask(() async {
                                  // Play media only if the radio station is turned off
                                  if (!isRadioOn) {
                                    await audioPlayer.play();
                                  }
                                });
                              }

                              if (isRadioOn && isRadioPaused) {
                                radioPlayer.play();
                              }
                            }
                          },
                        ),
                      ),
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
                            Navigator.pop(context, "");

                            await AppDatabase.instance.removeMediaFromPlaylist(
                              playlistName: playListName!,
                              mediaPath: mediaModel.path,
                              context: context,
                            );

                            if (context.mounted) {
                              showFileDeletedMessageSnackBar(
                                context,
                                mediaModel.name,
                                AppLocalizations.of(
                                  context,
                                )!.removed_from_this_playlist,
                              );
                            }

                            rebuildPlaylistScreenNotifier();
                            rebuildMediaListScreenNotifier();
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
                            await AppDatabase.instance.removeFromFavorites(
                              context: context,
                              mediaPath: mediaModel.path,
                            );

                            if (context.mounted) {
                              showFileDeletedMessageSnackBar(
                                context,
                                mediaModel.name,
                                AppLocalizations.of(
                                  context,
                                )!.removed_from_favorites,
                              );
                            }

                            hideMiniPlayerNotifier(false);

                            rebuildFavoriteScreenNotifier();
                          },
                        ),
                      ),
                    if (!isFromFavoriteScreen)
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
                                        mediaPath: mediaModel.path,
                                      );

                                  if (context.mounted) {
                                    showFileDeletedMessageSnackBar(
                                      context,
                                      mediaModel.name,
                                      AppLocalizations.of(
                                        context,
                                      )!.removed_from_favorites,
                                    );
                                  }

                                  hideMiniPlayerNotifier(false);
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
                                  await AppDatabase.instance.addToFavorites(
                                    mediaModel,
                                  );

                                  if (context.mounted) {
                                    addedToFavoritesSnackBar(
                                      context: context,
                                      text: mediaModel.name,
                                      message: AppLocalizations.of(
                                        context,
                                      )!.added_to_favorites,
                                    );
                                  }
                                  hideMiniPlayerNotifier(false);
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

                          hideMiniPlayerNotifier(true);

                          final result = await showModalBottomSheet<String>(
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return AddMediaToPlaylistBottomSheet(
                                mediaModels: mediaModel,
                              );
                            },
                          );

                          if (result == "hide_bottom_player") {
                            hideMiniPlayerNotifier(true);
                          } else {
                            hideMiniPlayerNotifier(false);
                          }
                        },
                      ),
                    ),
                    //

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
                                size: 34,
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
                            playNextFilePath: mediaModel.path,
                            context: context,
                            audioRoute: audioRoute,
                          );
                          Navigator.pop(context);
                          showAddedToPlaylistSnackBar(
                            context,
                            "Media",
                            mediaName(mediaModel.path),
                            AppLocalizations.of(context)!.added_to_play_next,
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
                            mediaPath: mediaModel.path,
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
                          Navigator.pop(context);

                          await AppDatabase.instance.addBlocked(
                            mediaModel.path,
                          );
                          await AppDatabase.instance.deleteMediaPath(
                            mediaModel.path,
                          );

                          // Remove media from the persist playlist state
                          await AppDatabase.instance
                              .removeMusicFromPersistPlaylist(
                                targetPath: mediaModel.path,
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
                              mediaName: mediaName(mediaModel.name),
                              mediaType: mediaModel.mediaType,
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
                                size: 33,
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
                          final result = await showModalBottomSheet<String>(
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return DeleteMediaConfirmationDialog(
                                mediaPath: mediaModel.path,
                              );
                            },
                          );

                          if (result == "close_song_preview_bottom_sheet") {
                            if (context.mounted) {
                              Navigator.pop(
                                context,
                                "close_song_preview_bottom_sheet",
                              );
                            }
                          } else if (result == "canceled") {
                            hideMiniPlayerNotifier(false);

                            if (context.mounted) {
                              Navigator.pop(context);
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
