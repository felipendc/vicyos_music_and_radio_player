import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/search_bar_handler/search_songs_stations_handler.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RadioSearchTextField extends StatelessWidget {
  const RadioSearchTextField({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController searchBoxController = TextEditingController();
    FocusNode searchBarKeyboardFocusNode = FocusNode();
    // Ensure the search runs only once

    Timer? debounce;

    void onTextChanged(String text) {
      // If there is a previous timer, cancel it to avoid multiple concurrent searches
      debounce?.cancel();

      String trimmedText = text.trim();

      if (trimmedText.isEmpty) {
        foundStations.clear();
        isSearchingMediaNotifier(Searching.none);
        isSearchTypingNotifier(false);
        return;
      }

      // Create a new timer that will execute the search after 800ms
      // This will fix the issue where the function returns wrong results
      //  This is because the function didn't even had time to clear the
      //  foundStations and foundStationNames lists
      debounce = Timer(Duration(milliseconds: 800), () async {
        foundStations.clear();
        isSearchTypingNotifier(true);
        await searchRadioStationsByName(
          allRadioStationCountryList,
          trimmedText,
        );
      });
    }

    void clearSearch() {
      searchBoxController.clear();
      foundStations.clear();
      isSearchingMediaNotifier(Searching.none);
      isSearchTypingNotifier(false);
      foundStations.clear();
    }

    return TextField(
      textAlignVertical: TextAlignVertical.center,
      controller: searchBoxController,
      focusNode: searchBarKeyboardFocusNode,
      // Linking the FocusNode to the TextField
      onChanged: onTextChanged,
      // Detects text changes
      style: const TextStyle(
        color: Colors.white,
        letterSpacing: 0.2,
        fontFamily: "RobotoRegular",
        // fontWeight: FontWeight.w400,
        fontVariations: [
          FontVariation('wdth', 100),
          FontVariation('wght', 500),
        ],
      ),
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
        filled: true,
        fillColor: const Color(0xff24273A),
        // TextField background color
        contentPadding: const EdgeInsets.only(
          left: 16,
          right: 48,
          top: 12,
          bottom: 12,
        ),
        // Padding adjustment
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), //30
          borderSide: BorderSide.none,
        ),
        suffixIcon: StreamBuilder<bool>(
          stream: isSearchTypingStreamController.stream,
          builder: (context, snapshot) {
            bool isNowTyping = snapshot.data ?? false;
            if (isNowTyping == true) {
              return Padding(
                padding: const EdgeInsets.only(
                  right: 8,
                ), // Small space for the icon
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: clearSearch, // Clears the text when "X" is pressed
                ),
              );
            } else {
              return Padding(
                padding: const EdgeInsets.only(
                  right: 8,
                ), // Small space for the icon
                child: const Icon(
                  Icons.search,
                  color: Colors.white70,
                ), // Search icon when empty
              );
            }
          },
        ),
      ),
    );
  }
}
