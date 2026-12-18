import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/text_separator_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/favorite.song.screen.dart';
import 'package:vicyos_music/app/view/screens/playlists_screen.dart';
import 'package:vicyos_music/app/view/screens/all_songs_screen.dart';
import 'package:vicyos_music/app/view/screens/all_videos_screen.dart';
import 'package:vicyos_music/app/view/screens/widgets/home_screen/home_screen_tab_bar_widgets/home_screen_tab_bar_buttons.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class HomeScreenScrollableTabBar extends StatelessWidget {
  const HomeScreenScrollableTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
      ),
      child: Container(
        height: 37,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
        ),
        child: StreamBuilder(
            stream: currentMediaNavigationRouteStreamController.stream,
            builder: (context, asyncSnapshot) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    HomeTabBarButtons(
                      title: AppLocalizations.of(context)!.videos,
                      routeType: NavigationButtons.video,
                      screen: AllVideosScreen(),
                    ),
                    TextSeparator(),
                    HomeTabBarButtons(
                      title: AppLocalizations.of(context)!.songs,
                      routeType: NavigationButtons.music,
                      screen: AllMediaScreen(),
                    ),
                    TextSeparator(),
                    HomeTabBarButtons(
                      title: AppLocalizations.of(context)!.favorites,
                      routeType: NavigationButtons.favorites,
                      screen: FavoriteMediaScreen(),
                    ),
                    TextSeparator(),
                    HomeTabBarButtons(
                      title: AppLocalizations.of(context)!.playlists,
                      routeType: NavigationButtons.playlists,
                      screen: PlaylistsScreen(),
                    ),
                  ],
                ),
              );
            }),
      ),
    );
  }
}
