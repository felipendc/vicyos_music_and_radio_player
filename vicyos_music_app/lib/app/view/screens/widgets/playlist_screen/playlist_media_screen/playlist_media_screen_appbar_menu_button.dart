import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/playlist_bottomsheets/bottom_sheet_playlist_song_menu.dart';
import 'package:vicyos_music/database/database.dart';

class PlaylistMediaScreenAppBarMenuButton extends StatelessWidget {
  final int playlistModelIndex;

  const PlaylistMediaScreenAppBarMenuButton({
    super.key,
    required this.playlistModelIndex,
  });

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
            // Load updated playlists directly from database.
            final playlist = await AppDatabase.instance.getAllPlaylists();

            if (!context.mounted) return;

            if (playlist.isEmpty || playlistModelIndex >= playlist.length) {
              return;
            }

            hideMiniPlayerNotifier(true);

            final result = await showModalBottomSheet<String>(
              backgroundColor: Colors.transparent,
              context: context,
              builder: (context) {
                return PlaylistMediaMenuBottomSheet(
                  playlistModel: playlist[playlistModelIndex],
                );
              },
            );

            if (!context.mounted) return;

            if (result == "playlist_was_deleted") {
              Navigator.pop(context);
            }

            if (result == "hide_bottom_player") {
              hideMiniPlayerNotifier(true);
            } else {
              hideMiniPlayerNotifier(false);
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
