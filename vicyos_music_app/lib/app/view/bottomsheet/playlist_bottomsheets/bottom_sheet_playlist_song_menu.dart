import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

import 'bottom_sheet_delete_playlist_confirmation.dart';
import 'bottom_sheet_rename_playlist.dart';

class PlaylistMediaMenuBottomSheet extends StatefulWidget {
  final Playlists playlistModel;

  const PlaylistMediaMenuBottomSheet({super.key, required this.playlistModel});

  @override
  State<PlaylistMediaMenuBottomSheet> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<PlaylistMediaMenuBottomSheet> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(25),
        bottom: Radius.circular(0),
      ),
      child: Container(
        color: TColor.bg,
        height: 350, // Adjust the height as needed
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
                  // mainAxisAlignment: MainAxisAlignment.center,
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
                              Text(
                                "${AppLocalizations.of(context)!.playlist}:",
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
                              ),
                              SizedBox(
                                height: 30,
                                width: 270,
                                // color: Colors.grey,
                                child: Text(
                                  widget.playlistModel.playlistName,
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
                                Icons.queue_music_rounded,
                                color: TColor.focus,
                                size: 38,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.rename_this_playlist,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          hideMiniPlayerNotifier(true);
                          Navigator.pop(context, "hide_bottom_player");

                          final result = await showModalBottomSheet<String>(
                            backgroundColor: Colors.transparent,
                            context: context,
                            isScrollControlled: true,
                            builder: (BuildContext context) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: MediaQuery.of(
                                    context,
                                  ).viewInsets.bottom,
                                ),
                                child: RenamePlaylistBottomSheet(
                                  playlistName:
                                      widget.playlistModel.playlistName,
                                ),
                              );
                            },
                          );

                          if (result == "hide_bottom_player") {
                            // "When the bottom sheet is closed, send a signal to show the mini player again."
                            hideMiniPlayerNotifier(true);
                          } else {
                            // "When the bottom sheet is closed, send a signal to show the mini player again."
                            hideMiniPlayerNotifier(false);
                          }
                        },
                      ),
                    ),

                    const Divider(
                      color: Colors.white12,
                      indent: 74,
                      endIndent: 10,
                      height: 1,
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
                                Icons.queue_music_rounded,
                                color: TColor.focus,
                                size: 38,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.export_this_playlist,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          await AppDatabase.instance.exportPlaylistBackup(
                            playlistName: widget.playlistModel.playlistName,
                            context: context,
                          );

                          if (context.mounted) {
                            Navigator.pop(context, "");
                          }

                          // "When the bottom sheet is closed, send a signal to show the mini player again."
                          hideMiniPlayerNotifier(false);
                        },
                      ),
                    ),
                    const Divider(
                      color: Colors.white12,
                      indent: 74,
                      endIndent: 10,
                      height: 1,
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
                                Icons.delete_sweep_outlined,
                                color: TColor.focus,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.delete_this_playlist,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          hideMiniPlayerNotifier(true);

                          final result = await showModalBottomSheet<String>(
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return DeletePlaylistConfirmationBottomSheet(
                                playlistName: widget.playlistModel.playlistName,
                              );
                            },
                          );

                          if (result == "playlist_was_deleted") {
                            if (context.mounted) {
                              Navigator.pop(context, "playlist_was_deleted");
                            }

                            // "When the bottom sheet is closed, send a signal to show the mini player again."
                            hideMiniPlayerNotifier(false);
                          } else {
                            // "When the bottom sheet is closed, send a signal to show the mini player again."
                            hideMiniPlayerNotifier(true);
                          }
                        },
                      ),
                    ),
                    // const Divider(
                    //   color: Colors.white12,
                    // indent: 74,
                    // endIndent: 10,
                    //   height: 1,
                    // ),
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
