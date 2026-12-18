
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/appbar_title_and_subtitle_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/music_rotating_aura_avatar_about_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/open_radio_screen_button_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/resync_media_files_button_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/unlock_pro_version_button_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/lifecycle_handler/permission_lifecycle_handler.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/services/music_watcher.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/view/screens/widgets/home_screen/home_screen_listview_widgets/home_screen_listview.dart';
import 'package:vicyos_music/app/view/screens/widgets/home_screen/home_screen_tab_bar_widgets/home_screen_scrollable_tab_bar.dart';
import 'package:vicyos_music/app/view/screens/widgets/media_search_box.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';


Future<void> initSyncMediaFiles({
  required bool isFromMediaWatcherListener,
}) async {
  // Fetch the media folders
  await startSyncingMediaFiles(
    isFromMediaWatcherListener: isFromMediaWatcherListener,
  );

  // Start the Singleton MediaQuery listener
  MusicWatcher.instance.start();
}

class HomeScreen extends StatefulWidget {
  final BuildContext context;

  const HomeScreen({
    super.key,
    required this.context,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PermissionLifecycleHandler lifecycle;

  @override
  void initState() {
    super.initState();

    // Set system status and navigation bar theme
    systemStatusAndNavigationBarMainTheme();

    // Set the preferred screen orientations
    setScreenOrientation();

    // Initialize media synchronization
    initSyncMediaFiles(
      isFromMediaWatcherListener: false,
    );

    // Initialize permission lifecycle handler
    lifecycle = PermissionLifecycleHandler(
      onResume: () async {
        if (appSettingsWasOpened) {
          await startSyncingMediaFiles(
            isFromMediaWatcherListener: false,
          );

          if (!mounted) return;

          rebuildHomePageFolderListNotifier(
            FetchingMedia.done,
          );
        }

        appSettingsWasOpened = false;
      },
    );
  }

  @override
  void dispose() {
    // Dispose the permission lifecycle handler here if
    // PermissionLifecycleHandler exposes a dispose() method.

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);

    return StreamBuilder<FetchingMedia>(
      stream: rebuildHomePageFolderListStreamController.stream,
      builder: (context, snapshot) {
        final FetchingMedia fetchingResult =
            snapshot.data ?? FetchingMedia.nullValue;

        return SafeArea(
          child: Scaffold(
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 13.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          0,
                          8,
                          10,
                        ),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: AppbarTitleAndSubtitle(
                                title: AppLocalizations.of(
                                  context,
                                )!.welcome_to,
                                subtitle: AppLocalizations.of(
                                  context,
                                )!.vicyos_music,
                              ),
                            ),

                            Row(
                              children: [
                                UnlockProVersion(),

                                ResyncMediaFilesButton(),

                                OpenRadioScreenButton(),

                                MusicRotatingAuraAvatarAbout(
                                  media: media,
                                ),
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

                HomeScreenScrollableTabBar(),

                HomeScreenListview(
                  streamBuilderResult: fetchingResult,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
