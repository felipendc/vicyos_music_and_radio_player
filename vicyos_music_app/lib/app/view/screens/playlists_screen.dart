
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/music_rotating_aura_avatar_about_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/app_bar_close_button_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/appbar_subtitle_for_vmfp_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/appbar_title_for_vmfp_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/view/screens/loading_screen.dart';
import 'package:vicyos_music/app/view/screens/widgets/media_search_box.dart';
import 'package:vicyos_music/app/view/screens/widgets/playlist_screen/playlist_screen_gridview.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

import 'widgets/playlist_screen/playlist_appbar_menu.dart';

class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    var media = MediaQuery.sizeOf(context);

    return StreamBuilder<void>(
      stream: rebuildPlaylistScreenStreamController.stream,
      builder: (context, snapshot) {
        return SafeArea(
          child: Scaffold(
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 13.0),
                  child: Container(
                    decoration: BoxDecoration(),
                    child: Column(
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
                                  AppbarTitleForVMFP(
                                    title: AppLocalizations.of(
                                      context,
                                    )!.playlists,
                                  ),
                                  FutureBuilder<int>(
                                    future: AppDatabase.instance
                                        .getPlaylistLength(),
                                    builder: (context, snapshot) {
                                      final playlists = snapshot.data ?? 0;
                                      return AppbarSubtitleForVmfp(
                                        subtitle: AppLocalizations.of(
                                          context,
                                        )!.total_of_playlist(playlists),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  AppBarCloseButton(),
                                  AppBarPlaylistMenuButton(),
                                  MusicRotatingAuraAvatarAbout(media: media),
                                ],
                              ),
                            ],
                          ),
                        ),
                        MediaSearchBox(
                          mediaType: MediaTypeFilter.audioAndVideo,
                        ),
                      ],
                    ),
                  ),
                ),

                // List of playlist in Grid view
                (playlistScreenStatus == LoadingScreenStatus.loading)
                    ? LoadingScreen(currentStatus: FetchingMedia.fetching)
                    : PlaylistScreenGridview(),
              ],
            ),
          ),
        );
      },
    );
  }
}