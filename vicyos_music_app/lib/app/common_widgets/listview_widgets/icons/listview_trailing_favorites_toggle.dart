import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class ListviewFavoriteMediaToggle extends StatelessWidget {
  final String mediaPath;
  const ListviewFavoriteMediaToggle({super.key, required this.mediaPath});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 47.5,
      height: 47.5,
      child: StreamBuilder(
        stream: isMediaFavoriteToggleStreamController.stream,
        builder: (context, asyncSnapshot) {
          return FutureBuilder(
            future: AppDatabase.instance.isFavorite(mediaPath),
            builder: (context, asyncSnapshot) {
              final isMediaFavorite = asyncSnapshot.data ?? false;

              if (isMediaFavorite) {
                return IconButton(
                  splashRadius: 20,
                  iconSize: 22,
                  onPressed: () async {
                    await AppDatabase.instance.removeFromFavorites(
                      context: context,
                      mediaPath: mediaPath,
                    );

                    isMediaFavoriteToggleNotifier();
                    rebuildFavoriteScreenNotifier();

                    if (context.mounted) {
                      showFileDeletedMessageSnackBar(
                        context,
                        mediaName(mediaPath),
                        AppLocalizations.of(context)!.removed_from_favorites,
                      );
                    }
                  },
                  icon: Icon(Icons.favorite, color: TColor.focus),
                );
              } else {
                return Material(
                  color: Colors.transparent,
                  child: IconButton(
                    color: Color.fromARGB(255, 153, 156, 174),
                    padding: EdgeInsets.zero,
                    splashRadius: 20,
                    iconSize: 22,
                    onPressed: () async {
                      // Get the AudioInfo model of the file path from db
                      final mediaPathAsModel = await AppDatabase.instance
                          .returnMediaPathAsModel(mediaPath);

                      await AppDatabase.instance.addToFavorites(
                        mediaPathAsModel.first,
                      );
                      isMediaFavoriteToggleNotifier();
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
                    icon: Icon(Icons.favorite_border_rounded),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
