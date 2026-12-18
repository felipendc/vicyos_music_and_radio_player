import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/widgets/favorite_screen/favorite_screen_bottom_sheet.dart';
import 'package:vicyos_music/database/database.dart';

class AppBarFavoriteMenuButton extends StatelessWidget {
  const AppBarFavoriteMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: 45,
        height: 45,
        child: IconButton(
          splashRadius: 20,
          iconSize: 10,
          onPressed: () async {
            final favoriteTableIsEmpty = await AppDatabase.instance
                .isFavoritesEmpty();

            hideMiniPlayerNotifier(true);

            if (context.mounted) {
              final result = await showModalBottomSheet<String>(
                backgroundColor: Colors.transparent,
                context: context,
                builder: (BuildContext context) {
                  return FavoriteScreenBottomSheet(
                    favoriteTableIsEmpty: favoriteTableIsEmpty,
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
            }
          },
          icon: Image.asset(
            "assets/img/menu/menu_open.png",
            color: TColor.lightGray,
          ),
        ),
      ),
    );
  }
}
