import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/music_rotating_aura_avatar_about_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/app_bar_close_button_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/appbar_subtitle_for_vmfp_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/appbar_title_for_vmfp_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/permission_handler/permission_handler.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/widgets/media_search_box.dart';
import 'package:vicyos_music/app/view/screens/widgets/all_videos_screen/show_all_video_screen_listview_widgets/grant_permission_for_video_screen.dart';
import 'package:vicyos_music/app/view/screens/widgets/all_videos_screen/show_all_video_screen_listview_widgets/videos_screen_listview.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';



class AllVideosScreen extends StatelessWidget {
  const AllVideosScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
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
                Container(
                  decoration: BoxDecoration(
                    // color: Colors.grey,
                    color: Color(0xff181B2C),
                  ),
                  // height: deviceTypeIsTablet() ? 140 : 135,
                  // Loading enabled
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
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
                                    AppbarTitleForVMFP(
                                      title: AppLocalizations.of(context)!
                                          .all_videos,
                                    ),
                                    FutureBuilder(
                                        future: AppDatabase.instance
                                            .getMediaFromDBLength(
                                            filter:
                                            MediaTypeFilter.videoOnly),
                                        builder: (context, snapshot) {
                                          final totalOfVideos =
                                              snapshot.data ?? 0;

                                          return AppbarSubtitleForVmfp(
                                            subtitle: AppLocalizations.of(
                                                context)!
                                                .total_of_videos(totalOfVideos),
                                          );
                                        }),
                                  ],
                                ),
                              ),
                              AppBarCloseButton(),
                              MusicRotatingAuraAvatarAbout(media: media),
                            ],
                          ),
                        ),
                        MediaSearchBox(
                          mediaType: MediaTypeFilter.videoOnly,
                        ),
                      ],
                    ),
                  ),
                ),
                isAndroid13orUp
                    ? isPermissionForVideosGranted
                    ? AllVideosScreenListview()
                    : GrantPermissionForVideoScreen()
                    : AllVideosScreenListview(),
              ],
            ),
          ),
        );
      },
    );
  }
}