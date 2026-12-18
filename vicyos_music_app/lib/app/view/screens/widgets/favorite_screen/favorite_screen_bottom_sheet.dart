import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/text_styles/text_styles_smartphone.dart';
import 'package:vicyos_music/app/view/screens/widgets/favorite_screen/import_favorites_options.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class FavoriteScreenBottomSheet extends StatelessWidget {
  final bool favoriteTableIsEmpty;
  const FavoriteScreenBottomSheet({
    super.key,
    required this.favoriteTableIsEmpty,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(25),
        bottom: Radius.circular(0),
      ),
      child: Container(
        color: TColor.bg,
        height: favoriteTableIsEmpty ? 245 : 300, // Adjust the height as needed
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
                                "${AppLocalizations.of(context)!.favorites}:",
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
                                  AppLocalizations.of(context)!.what_to_do,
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
                              padding: const EdgeInsets.only(left: 2),
                              child: ImageIcon(
                                AssetImage("assets/img/menu/import.png"),
                                color: TColor.focus,
                                size: 35,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          AppLocalizations.of(context)!.import_favorites,
                          style: bottomSheetTextStyles,
                        ),
                        contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                        onTap: () async {
                          if (favoriteTableIsEmpty) {
                            await AppDatabase.instance
                                .importFavoritesBackupAndMerge(
                                  context: context,
                                );

                            if (context.mounted) {
                              Navigator.pop(context, "");
                            }
                          } else {
                            if (context.mounted) {
                              Navigator.pop(context, "hide_bottom_player");
                            }

                            if (context.mounted) {
                              final result = await showModalBottomSheet<String>(
                                backgroundColor: Colors.transparent,
                                context: context,
                                builder: (BuildContext context) {
                                  return ImportOptions();
                                },
                              );

                              if (result == "hide_bottom_player") {
                                // "When the bottom sheet is closed, send a signal to show the mini player again."
                                hideMiniPlayerNotifier(true);
                              } else {
                                // "When the bottom sheet is closed, send a signal to show the mini player again."
                                hideMiniPlayerNotifier(false);
                              }
                            }
                          }
                        },
                      ),
                    ),

                    // const Divider(
                    //   color: Colors.white12,
                    //   indent: 70,
                    //   endIndent: 25,
                    //   height: 1,
                    // ),
                    if (!favoriteTableIsEmpty)
                      Material(
                        color: Colors.transparent,
                        child: ListTile(
                          leading: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: SizedBox(
                              width: 54,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 17),
                                child: ImageIcon(
                                  AssetImage("assets/img/menu/export.png"),
                                  color: TColor.focus,
                                  size: 35,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            AppLocalizations.of(context)!.export_favorites,
                            style: bottomSheetTextStyles,
                          ),
                          contentPadding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
                          onTap: () async {
                            if (context.mounted) {
                              Navigator.pop(context, "");
                            }

                            // "When the bottom sheet is closed, send a signal to show the mini player again."
                            hideMiniPlayerNotifier(false);

                            await AppDatabase.instance.exportFavoritesBackup(
                              context,
                            );
                          },
                        ),
                      ),

                    // const Divider(
                    //   color: Colors.white12,
                    //   indent: 70,
                    //   endIndent: 25,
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
