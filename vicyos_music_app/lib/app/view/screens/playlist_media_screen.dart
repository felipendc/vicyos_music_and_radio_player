import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/music_rotating_aura_avatar_about_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/app_bar_close_button_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/view/screens/widgets/media_search_box.dart';
import 'package:vicyos_music/app/view/screens/widgets/playlist_screen/playlist_media_screen/playlist_media_screen_appbar_menu_button.dart';
import 'package:vicyos_music/app/view/screens/widgets/playlist_screen/playlist_media_screen/playlist_media_screen_appbar_title_and_subtitle.dart';
import 'package:vicyos_music/app/view/screens/widgets/playlist_screen/playlist_media_screen/playlist_media_screen_listview.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class PlaylistMediaScreen extends StatelessWidget {
  final int playlistModelIndex;

  const PlaylistMediaScreen({super.key, required this.playlistModelIndex});

  @override
  Widget build(BuildContext context) {
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    var media = MediaQuery.sizeOf(context);

    return StreamBuilder<void>(
      stream: rebuildMediaListScreenStreamController.stream,
      builder: (context, snapshot) {
        return SafeArea(
          child: Scaffold(
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 13.0),
                  child: Container(
                    decoration: BoxDecoration(
                      // color: Colors.grey,
                      color: Color(0xff181B2C),
                    ),
                    height: deviceTypeIsTablet() ? 135 : 130,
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
                                    PlaylistMediaScreenAppBarTitleAndSubtitle(
                                      title:
                                          "${AppLocalizations.of(context)!.playlist}:",
                                      playlistModelIndex: playlistModelIndex,
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  AppBarCloseButton(),
                                  PlaylistMediaScreenAppBarMenuButton(
                                    playlistModelIndex: playlistModelIndex,
                                  ),
                                  // About App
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
                Expanded(
                  child: PlaylistMediaScreenListview(
                    playlistModelIndex: playlistModelIndex,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
