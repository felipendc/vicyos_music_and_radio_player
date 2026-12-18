import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/bottom_music_player_widgets/bottom_fade_widget.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/view/screens/playlist_media_screen.dart';
import 'package:vicyos_music/app/view/screens/widgets/playlist_screen/playlist_card.dart';
import 'package:vicyos_music/database/database.dart';

class PlaylistScreenGridview extends StatelessWidget {
  const PlaylistScreenGridview({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
      stream: currentMediaNameStreamController.stream,
      builder: (context, snapshot) {
        return FutureBuilder<List<Playlists>>(
          future: AppDatabase.instance.getAllPlaylists(),
          builder: (context, snapshot) {
            final playlists = snapshot.data ?? [];

            return Expanded(
              flex: 1,
              child: Stack(
                children: [
                  GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                    itemCount: playlists.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: (deviceTypeIsTablet()) ? 3 : 2,
                      childAspectRatio: 0.9,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        child: PlaylistCard(
                          playlistModel: playlists,
                          index: index,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            slideRightLeftTransition(
                              PlaylistMediaScreen(playlistModelIndex: index),
                            ),
                          );
                        },
                      );
                    },
                  ),

                  // OVERLAY WITH GRADIENT ONLY FOR SMARTPHONE
                  if (deviceType == DeviceType.smartphone) const BottomFade(),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
