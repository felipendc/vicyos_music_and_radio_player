import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class PlaylistMediaScreenAppBarTitleAndSubtitle extends StatelessWidget {
  final String title;
  final int playlistModelIndex;

  const PlaylistMediaScreenAppBarTitleAndSubtitle(
      {super.key, required this.title, required this.playlistModelIndex});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 25, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${AppLocalizations.of(context)!.playlist}:",
            style: TextStyle(
              color: TColor.primaryText28.withValues(alpha: 0.84),
              fontSize: 15,
              fontWeight: FontWeight.w400,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  offset: Offset(1, 1),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
          StreamBuilder(
              stream: rebuildPlaylistScreenStreamController.stream,
              builder: (context, asyncSnapshot) {
                return FutureBuilder<List<Playlists>>(
                    future: AppDatabase.instance.getAllPlaylists(),
                    builder: (context, snapshot) {
                      // Treating the waiting
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox();
                      }

                      if (snapshot.hasError) {
                        return const SizedBox();
                      }

                      final playlists = snapshot.data ?? [];

                      if (playlists.isEmpty ||
                          playlistModelIndex >= playlists.length) {
                        return const SizedBox();
                      }

                      final playlistIndex = playlists[playlistModelIndex];
                      return Text(
                        playlistIndex.playlistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: TColor.primaryText.withValues(alpha: 0.84),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          shadows: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              spreadRadius: 5,
                              blurRadius: 8,
                              offset: Offset(2, 4),
                            ),
                          ],
                        ),
                      );
                    });
              }),
        ],
      ),
    );
  }
}
