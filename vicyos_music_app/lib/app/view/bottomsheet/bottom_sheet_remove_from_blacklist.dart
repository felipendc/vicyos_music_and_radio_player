import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/home_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RemoveFromBlacklistBottomSheet extends StatelessWidget {
  final bool showLoadingScreen;

  const RemoveFromBlacklistBottomSheet({
    super.key,
    required this.showLoadingScreen,
  });

  @override
  Widget build(BuildContext context) {
    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(25),
        bottom: Radius.circular(0),
      ),
      child: Container(
        color: TColor.bg,
        height: 490, // Adjust the height as needed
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StreamBuilder<void>(
                                  stream: blockListBottomSheetStreamController
                                      .stream,
                                  builder: (context, asyncSnapshot) {
                                    return FutureBuilder<int>(
                                      future: AppDatabase.instance
                                          .getBlockedItemsCount(),
                                      builder: (context, futureSnapshot) {
                                        final blockListLength =
                                            futureSnapshot.data ?? 0;

                                        return Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.blocklist_title_plural(
                                            blockListLength,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: TColor.primaryText28
                                                .withValues(alpha: 0.84),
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
                                    );
                                  },
                                ),
                                SizedBox(
                                  height: 30,
                                  width: 270,
                                  // color: Colors.grey,
                                  child: StreamBuilder<void>(
                                    stream: blockListBottomSheetStreamController
                                        .stream,
                                    builder: (context, asyncSnapshot) {
                                      return FutureBuilder<int>(
                                        future: AppDatabase.instance
                                            .getBlockedItemsCount(),
                                        builder: (context, futureSnapshot) {
                                          final blockListLength =
                                              futureSnapshot.data ?? 0;

                                          return Text(
                                            AppLocalizations.of(
                                              context,
                                            )!.blocklist_subtitle_count(
                                              blockListLength,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: TColor.primaryText
                                                  .withValues(alpha: 0.84),
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                              shadows: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.2),
                                                  spreadRadius: 5,
                                                  blurRadius: 8,
                                                  offset: Offset(2, 4),
                                                ),
                                              ],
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
              child: StreamBuilder<void>(
                stream: blockListBottomSheetStreamController.stream,
                builder: (context, snapshot) {
                  return FutureBuilder<List<String>>(
                    future: AppDatabase.instance.getAllBlockedPaths(),
                    builder: (context, snapshot) {
                      // Treating the waiting
                      // if (snapshot.connectionState ==
                      //     ConnectionState.waiting) {
                      //   return const SizedBox();
                      // }

                      // If has error show a blank screen
                      if (snapshot.hasError) {
                        return const SizedBox();
                      }
                      final blocklist = snapshot.data ?? [];

                      return ListView.builder(
                        itemExtent: 67,
                        padding: const EdgeInsets.only(
                          left: 10,
                          // right: 5,
                          bottom: 50,
                        ),
                        itemCount: blocklist.length,
                        itemBuilder: (context, index) {
                          // final blockedPaths = blocklist[index].endsWith('.')
                          //     ? blocklist[index]
                          //     : '${blocklist[index]}/';
                          final removeFromBlocklist = blocklist[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GestureDetector(
                              child: ListTile(
                                title: Text(
                                  removeFromBlocklist,
                                  textAlign: TextAlign.start,
                                  overflow: TextOverflow.visible,
                                  style: TextStyle(
                                    color: TColor.lightGray,
                                    fontSize: 17,
                                  ),
                                ),
                                trailing: Material(
                                  color: Colors.transparent,
                                  child: IconButton(
                                    splashRadius: 20,
                                    iconSize: 26,
                                    onPressed: () async {
                                      rebuildHomePageFolderListNotifier(
                                        FetchingMedia.fetching,
                                      );
                                      final blockedPathsFormatted =
                                          blocklist[index].endsWith('.')
                                          ? mediaName(blocklist[index])
                                          : blocklist[index].toUpperCase();

                                      await AppDatabase.instance
                                          .removeBlockedPath(
                                            removeFromBlocklist,
                                          );

                                      // Rebuild Screens
                                      rebuildFavoriteScreenNotifier();
                                      rebuildMediaListScreenNotifier();
                                      rebuildPlaylistScreenNotifier();

                                      if (context.mounted) {
                                        itemsRemovedFromBlacklistSnackBar(
                                          context: context,
                                          text: blockedPathsFormatted,
                                          message: AppLocalizations.of(
                                            context,
                                          )!.removed_from_the_blocklist,
                                        );
                                      }

                                      // Rebuild screens
                                      blockListBottomSheetNotifier();
                                      initSyncMediaFiles(
                                        isFromMediaWatcherListener: true,
                                      );
                                      rebuildMediaListScreenNotifier();
                                      rebuildPlaylistScreenNotifier();
                                      rebuildFavoriteScreenNotifier();
                                    },
                                    icon: Icon(
                                      Icons.lock_open_rounded,
                                      size: 29,
                                      color: TColor.focusSecondary,
                                    ),
                                  ),
                                ),
                                onTap: null,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
            //----------------------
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
                    if (!await AppDatabase.instance.isBlocklistEmpty()) {
                      rebuildHomePageFolderListNotifier(FetchingMedia.fetching);
                      final blockListLength = await AppDatabase.instance
                          .getBlockedItemsCount();

                      await AppDatabase.instance.clearBlocklist();
                      if (context.mounted) {
                        itemsRemovedFromBlacklistSnackBar(
                          context: context,
                          text: AppLocalizations.of(
                            context,
                          )!.item_plural(blockListLength),
                          message: AppLocalizations.of(
                            context,
                          )!.removed_from_the_blocklist_plural(blockListLength),
                        );
                      }

                      // Rebuild screens
                      blockListBottomSheetNotifier();
                      initSyncMediaFiles(
                        isFromMediaWatcherListener: showLoadingScreen
                            ? false
                            : true,
                      );
                      rebuildMediaListScreenNotifier();
                      rebuildPlaylistScreenNotifier();
                      rebuildFavoriteScreenNotifier();

                      if (context.mounted) {
                        Navigator.pop(context, "close");
                      }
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
                    AppLocalizations.of(context)!.unblock_all,
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
            SizedBox(height: bottomNavbarHeight + 10),
          ],
        ),
      ),
    );
  }
}
