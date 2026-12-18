import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/screens/radio_search_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

//
class RadioHomeScreenSearchBox extends StatelessWidget {
  const RadioHomeScreenSearchBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8), // 10, 5, 10, 8
      child: GestureDetector(
        onTap: () async {
          Navigator.push(
            context,
            slideRightLeftTransition(const RadioSearchScreen()),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xff24273A),
            // Background color of the container
            borderRadius: BorderRadius.circular(14), // 30
          ),
          child: TextField(
            textAlignVertical: TextAlignVertical.center,
            // Attach FocusNode to the TextField
            autofocus: false,
            // Ensure the TextField doesn't autofocus
            enabled: false,
            // Disable the TextField to avoid interaction
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.search_with_ellipsis,
              hintStyle: const TextStyle(
                letterSpacing: 0.2,
                color: Colors.white60,
                fontFamily: "RobotoRegular",
                // fontWeight: FontWeight.w400,
                fontVariations: [
                  FontVariation('wdth', 100),
                  FontVariation('wght', 485),
                ],
              ),
              filled: false,
              fillColor: Colors.transparent,
              // Transparent background for TextField
              contentPadding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 0,
              ),
              border: InputBorder.none,
              // Removing border from TextField
              suffixIcon: Padding(
                padding: const EdgeInsets.only(left: 50),
                child: const Icon(Icons.search, color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
