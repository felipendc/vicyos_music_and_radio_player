import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';

// This helpers are meant to be used in the class: RadioStationsScreen()

final ScrollController radioCountriesTabScrollController = ScrollController();

bool canScrollLeft = false;
bool canScrollRight = deviceTypeIsTablet() ? false : true;
double radioScrollOffset = 0;

// Radio NavBar scroll listener
void radioCountriesTabScrollListener() {
  radioCountriesTabScrollController.addListener(() {
    if (!radioCountriesTabScrollController.hasClients) return;

    canScrollLeft = radioCountriesTabScrollController.offset > 0;

    canScrollRight = radioCountriesTabScrollController.offset <
        radioCountriesTabScrollController.position.maxScrollExtent;

    radioScrollOffset = radioCountriesTabScrollController.offset;

    radioCountriesNavBarScrollNotifier();
  });
}

// NOT USING IT FOR NOW!
// Place it inside the Widget build(BuildContext context) {*HERE*}
// void restoreRadioNavBarScrollPosition() {
//   WidgetsBinding.instance.addPostFrameCallback((_) {
//     if (radioCountriesTabScrollController.hasClients &&
//         radioCountriesTabScrollController.offset == 0 &&
//         radioScrollOffset > 0) {
//       radioCountriesTabScrollController.jumpTo(radioScrollOffset);
//     }
//   });
// }
