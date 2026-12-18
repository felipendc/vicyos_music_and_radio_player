import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/view/screens/search_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class MediaSearchBox extends StatelessWidget {
  final MediaTypeFilter mediaType;
  const MediaSearchBox({super.key, required this.mediaType});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 5, 12, 8), // 10, 5, 10, 8
      child: GestureDetector(
        onTap: () async {
          Navigator.push(
            context,
            slideRightLeftTransition(SearchScreen(mediaType: mediaType)),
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
                color: Colors.white60,
                letterSpacing: 0.2,
                fontFamily: "RobotoRegular",
                // fontWeight: FontWeight.w400,
                fontVariations: [
                  FontVariation('wdth', 100),
                  FontVariation('wght', 540),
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
