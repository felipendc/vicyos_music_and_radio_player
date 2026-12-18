import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/view/screens/widgets/home_screen/home_screen_tab_bar_widgets/aurora_bar.dart';

class HomeTabBarButtons extends StatelessWidget {
  final String title;
  final NavigationButtons routeType;
  final Widget screen;

  const HomeTabBarButtons({
    super.key,
    required this.title,
    required this.routeType,
    required this.screen,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: SizedBox(
        // color: Colors.white54,
        height: 32, // 27,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                letterSpacing: 0.2,
                fontVariations: [
                  FontVariation('wdth', 100),
                  FontVariation('wght', 520),
                ],
                color: Colors.white70,
                fontSize: 16.4,
              ),
            ),
            if (mediaCurrentRouteType.toString() == routeType.toString() &&
                audioPlayer.audioSources.isNotEmpty)
              Positioned(
                top: 29,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(80),
                  child: SizedBox(width: 40, child: const AuroraBar(height: 3)),
                ),
              ),
          ],
        ),
      ),
      onTap: () {
        Navigator.push(context, slideRightLeftTransition(screen));
      },
    );
  }
}
