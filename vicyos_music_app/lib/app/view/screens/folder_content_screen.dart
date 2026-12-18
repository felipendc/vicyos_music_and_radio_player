import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/appbar_title_and_subtitle_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/music_rotating_aura_avatar_about_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/app_bar_close_button_widget.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/widgets/media_folder_screen/appbar_menu_widget.dart';
import 'package:vicyos_music/app/view/screens/widgets/media_folder_screen/listview_widget.dart';
import 'package:vicyos_music/app/view/screens/widgets/media_search_box.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';


class FolderContentScreen extends StatelessWidget {
  final String folderName;
  final String folderPath;
  final int folderIndex;
  final List<MediaInfo> folderMediaList;

  const FolderContentScreen(
      {super.key,
        required this.folderName,
        required this.folderPath,
        required this.folderIndex,
        required this.folderMediaList});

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
                  // height: deviceTypeIsTablet() ? 135 : 130, // Loading enabled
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
                                    AppbarTitleAndSubtitle(
                                      title: AppLocalizations.of(context)!
                                          .folder_name,
                                      subtitle: folderName,
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  AppBarCloseButton(),
                                  FolderContentAppbarMenu(
                                    folderIndex: folderIndex,
                                    folderName: folderName,
                                    folderPath: folderPath,
                                  ),
                                  MusicRotatingAuraAvatarAbout(media: media),
                                ],
                              ),
                            ],
                          ),
                        ),
                        MediaSearchBox(
                          mediaType: MediaTypeFilter.audioAndVideo,
                        ),

                        // ================= SHOW FOLDER PATH MEDIA SCREEN =================
                        // TO RE-ENABLE IT, NEW UI LAYOUT ADAPTATIONS WILL NEED TO BE DONE!
                        // Padding(
                        //   padding: const EdgeInsets.only(
                        //     left: 30,
                        //     right: 30,
                        //   ),
                        //   child: SizedBox(
                        //     height: 25,
                        //     child: LayoutBuilder(
                        //       builder: (context, constraints) {
                        //         // Gets the width of Expanded
                        //         final double width = constraints.maxWidth;
                        //         return MarqueeTextForFolderPath(
                        //           centerText: true,
                        //
                        //           // Set dynamically based on layout
                        //           maxWidth: width,
                        //           text: showFolderPathForMediaScreen(folderPath),
                        //           style: TextStyle(
                        //               color: Colors.white70,
                        //               fontSize: 16,
                        //               fontWeight: FontWeight.w500),
                        //         );
                        //       },
                        //     ),
                        //   ),
                        // ),
                        // SizedBox(
                        //   height: 10,
                        // ),
                      ],
                    ),
                  ),
                ),
                FolderContentListview(
                  folderPath: folderPath,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}