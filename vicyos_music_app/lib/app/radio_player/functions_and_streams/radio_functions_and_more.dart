import 'package:audio_service/audio_service.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show BuildContext, Color;
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart' show Colors;
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/has_internet.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/heartbeat_effect_timer.dart';
import 'package:vicyos_music/app/radio_player/recordings/record_streaming.dart';
import 'package:vicyos_music/app/radio_player/widgets/show_radio_top_message.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/search_bar_handler/search_songs_stations_handler.dart';
import 'package:vicyos_music/app/view/screens/tablet_main_player_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

// ------------ RADIO FUNCTIONS, VARIABLES AND MORE ------------//

// Save all of the stations with connection error
Set<RadioStationInfo> stationStatusError = {};

// This will save the current radio station update status
bool isUpdatingRadioStations = false;

// Internal radio stations testing updates
// I will use this variable when I'm testing
// new radio stations or fixing urls
bool isRadioStationsInternalTesting = false;

// Enums for tracking last radio station manifest branch
enum RadioStationLastLocalManifestBranch { main, testing }

// Favorite radio station heartbeat effect
final favoriteRadioStationHeartbeatEffect = HeartbeatEffectTimer(isDemo: false);

// Enums for radio searching screen
enum Searching { searching, finished, none, nothingFound }

// Include all radio station country list
// It is a getter, it means that these lists will always be
// reloaded and updated all the time this getter is called.
// Other syntax:
// List<RadioStationInfo> get allRadioStationCountryList => [list1, list2...];
List<RadioStationInfo> get allRadioStationCountryList {
  return [
    ...radioStationListBrazil,
    ...radioStationListUnitedStates,
    ...radioStationListUnitedKingdom,
    ...radioStationListCanada,
    ...radioStationListAustralia,
  ];
}

// Enums for upgrading the radio stations in the db
enum RadioUpgradingStatus { upgrading, success, error, none }

// House Radio stations from DB
late List<RadioStationInfo> radioStationListBrazil;
late List<RadioStationInfo> radioStationListCanada;
late List<RadioStationInfo> radioStationListAustralia;
late List<RadioStationInfo> radioStationListUnitedKingdom;
late List<RadioStationInfo> radioStationListUnitedStates;

// Use it as String (RadioCountries.brazil.toString())
// It is good to keep the enum properties with the same order from the radio tab bar, just for reference
enum RadioCountries {
  none,
  brazil,
  unitedStates,
  unitedKingdom,
  canada,
  australia,
}

bool canUpdateRadioCurrentIndex = false;

// Playing radio from favorite screen or from stationList
enum RadioRoute { favorites, stationList }

List<RadioStationInfo> currentRadioStationCountryList = [];
late RadioCountries currentRadioStationTab;
RadioCountries lastRadioStationTab = RadioCountries.none;
String currentRadioStationCountryStreaming = "";

enum RadioStationConnectionStatus { online, error }

bool currentRadioStationWasPaused = false;
int currentRadioIndex = 0;
bool isRadioPlaying = false;
bool isRadioPaused = false;
bool isRadioStopped = isRadioOn ? false : true;
bool stationHasBeenSearched = false;
String currentRadioIndexUrl = "";
String currentRadioStationName = "";
String currentRadioStationLocation = "";
String currentRadioRoute = "";
String currentRadioStationID = "";
bool isRadioOn = false;
Color radioStationBtn = Color(0xFFFF0F7B);
bool radioStationFetchError = false;
late int radioStationErrorIndex;

// Stream Recorder
final StreamRecorder streamRecorder = StreamRecorder();

// Radio Player
late AudioPlayer radioPlayer;
final radioPlaylist = <AudioSource>[];

// ------------ RADIO FUNCTIONS --------------------//

void errorToFetchRadioStation(int index) {
  radioStationFetchError = true;
  radioStationErrorIndex = index;
}

Future<void> turnOnRadioStation() async {
  isRadioOn = true;
  isRadioPaused = false;
  radioStationBtn = Colors.green;
  currentRadioStationWasPaused = false;

  // Now that tha we are saving the playing state,
  // there is no need to use them anymore because I need to keep them on their last state
  // activeNavigationButton = "NavigationButtons.none"; // Manual attribution
  // mediaCurrentRouteType = "NavigationButtons.none"; // Via listener

  currentMediaNavigationRouteNotifier();
  switchingToRadioNotifier();
  updateRadioScreensNotifier();

  if (deviceType == DeviceType.tablet) {
    // Close Playing Queue and Playback Speed Bottom sheets when the radio is turned on
    final tabletPlayingQueueRoute = playingQueueBottomSheetTabletContext;
    final playbackSpeedRoute = audioPlayerPlaybackSpeedBottomSheetTabletContext;
    final playerPreviewAppBarActionsRoute =
        playerPreviewAppBarActionsBottomSheetTabletContext;

    if (tabletPlayingQueueRoute != null && tabletPlayingQueueRoute.isActive) {
      tabletPlayingQueueRoute.navigator?.removeRoute(tabletPlayingQueueRoute);
    }

    if (playbackSpeedRoute != null && playbackSpeedRoute.isActive) {
      playbackSpeedRoute.navigator?.removeRoute(playbackSpeedRoute);
    }

    if (playerPreviewAppBarActionsRoute != null &&
        playerPreviewAppBarActionsRoute.isActive) {
      playerPreviewAppBarActionsRoute.navigator?.removeRoute(
        playerPreviewAppBarActionsRoute,
      );
    }
  }
}

Future<void> turnOffRadioStation() async {
  radioStationBtn = const Color(0xFFFF0F7B);
  isRadioOn = false;

  // Stop radio favorite radio station heartbeat effect
  favoriteRadioStationHeartbeatEffect.stop();

  await radioPlayer.stop();
  await radioPlayer.clearAudioSources();
  radioPlaylist.clear();

  currentRadioIndexUrl = "";
  currentRadioStationLocation = "";
  currentRadioStationName = "";
  currentRadioStationID = "";
  currentRadioIndex = 0;

  currentRadioStationCountryStreaming = RadioCountries.none.toString();

  stationHasBeenSearched = false;
  // isRadioOn = false;
  isRadioPaused = false;
  currentRadioStationWasPaused = false;

  if (streamRecorder.isRecording) {
    streamRecorder.stopRecording();
  }

  switchingToRadioNotifier();
  updateRadioScreensNotifier();
  isFavoriteRadioStationNotifier();
  radioCountriesTabBarNotifier();

  if (deviceType == DeviceType.tablet) {
    // Close Radio Playback Speed Bottom sheet when radio is turned off
    final radioPlaybackSpeedBottomSheetRoute =
        radioPlayerPlaybackSpeedBottomSheetTabletContext;

    if (radioPlaybackSpeedBottomSheetRoute != null &&
        radioPlaybackSpeedBottomSheetRoute.isActive) {
      radioPlaybackSpeedBottomSheetRoute.navigator?.removeRoute(
        radioPlaybackSpeedBottomSheetRoute,
      );
    }
  }
}

Future<bool> checkStreamUrl(String url) async {
  try {
    final response = await http
        .head(Uri.parse(url))
        .timeout(const Duration(seconds: 5));

    // If the server responds with 200, 206, or 302 — the URL is valid
    return response.statusCode == 200 ||
        response.statusCode == 206 ||
        response.statusCode == 302;
  } catch (e) {
    // Any error (timeout, invalid host, etc.) -> the URL is broken
    return false;
  }
}

Future<void> radioSeekToNext(BuildContext context) async {
  if (radioPlayer.audioSources.length == 1) {
  } else {
    if (streamRecorder.isRecording) {
      streamRecorder.stopRecording();
      showRadioPlaybackSpeedWarningSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.radio_recording,
        message: AppLocalizations.of(
          context,
        )!.radio_recording_saved_successfully,
      );
    }

    radioPlayer.setSpeed(1.0);
    await radioPlayer.seekToNext();

    currentRadioStationWasPaused = false;
  }
}

Future<void> radioSeekToPrevious(BuildContext context) async {
  if (radioPlayer.audioSources.length == 1) {
  } else {
    if (streamRecorder.isRecording) {
      streamRecorder.stopRecording();
      showRadioPlaybackSpeedWarningSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.radio_recording,
        message: AppLocalizations.of(
          context,
        )!.radio_recording_saved_successfully,
      );
    }
    radioPlayer.setSpeed(1.0);
    await radioPlayer.seekToPrevious();

    currentRadioStationWasPaused = false;
  }
}

Future<void> playRadioStation({
  bool? isFromPowerButton,
  required RadioRoute radioRoute,
  required BuildContext context,
  required int index,
  required List<RadioStationInfo> radioStationCountryList,
}) async {
  // Save the song current duration, if the music player playlist is not empty
  if (audioPlayer.audioSources.isNotEmpty) {
    // Save music player current duration
    await AppDatabase.instance.saveMediaCurrentDurationState(
      currentDuration: currentMediaDurationPosition.inSeconds.toInt(),
    );
  }

  // Stop player clean playlist and reset media player UI variables
  // await clearPlaylist();
  audioPlayer.stop();

  // Restore media player state
  // await AppDatabase.instance.initRestorePlayerPersistState();

  // Save radio state
  await AppDatabase.instance.saveRadioState(
    route: radioRoute,
    stationList: radioStationCountryList,
    streamingIndex: index,
  );

  // If the current radio station country index is the same as the last radio country
  // Check the new index is different, if so, the radio player event listener is warned to be updated
  if (index == currentRadioIndex &&
      radioStationCountryList[index].radioStationId != currentRadioStationID) {
    canUpdateRadioCurrentIndex = true;
  } else {
    canUpdateRadioCurrentIndex = false;
  }

  // Turn off radio station if there is no internet connection
  if (!await hasInternet()) {
    if (context.mounted) {
      noInternetConnectionSnackBar(context);
    }

    if (isRadioOn) {
      await turnOffRadioStation();
    }
    // Stop the code here!
    // Nothing will be ran after the return statement
    return;
  }

  // // Prevent to make multiple calls before the radioPlayer
  // // finishes the ProcessingState.loading, this will prevent
  // // the error: Unhandled Exception: UnimplementedError: dispose() has not been implemented.
  // if (radioPlayer.processingState == ProcessingState.loading ||
  //     radioPlayer.processingState == ProcessingState.buffering &&
  //         currentRadioStationID ==
  //             radioStationCountryList[index].radioStationId) {
  //   return;
  // }

  // Set the currentRadioStationID to avoid StreamBuilder won't updating the listview
  currentRadioStationID = radioStationCountryList[index].radioStationId;

  // Save the currentRadioStationCountryList
  currentRadioStationCountryList = radioStationCountryList;

  // ============================================
  // Fix: Now, when the user turns off the radio by tapping the ( Power on / off ) button,
  // if the user tries tap on the same index the radio was playing before being turned off
  // the Aurora tab bar will be enabled again on the current active tab.

  // Saving the radio's RadioCountries.country (country name) tapped index
  currentRadioStationCountryStreaming = currentRadioStationCountryList[index]
      .radioStationCountry
      .toString();

  // Set the new radio station tab
  if (isFromPowerButton != null && isFromPowerButton) {
    currentRadioStationTab = RadioCountries.values.byName(
      currentRadioStationCountryStreaming.split(".").last,
    );
  }

  // Update the radio tab bar
  radioCountriesTabBarNotifier();
  // ============================================

  if (streamRecorder.isRecording) {
    streamRecorder.stopRecording();
    if (context.mounted) {
      showRadioPlaybackSpeedWarningSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.radio_recording,
        message: AppLocalizations.of(
          context,
        )!.radio_recording_saved_successfully,
      );
    }
  }

  currentRadioStationWasPaused = false;
  stationHasBeenSearched = false;
  radioPlayer.setSpeed(1.0);
  isRadioPaused = false;
  currentRadioIndex = index;

  turnOnRadioStation();

  // Clear and re-add all the radio_player stations to the "radioPlaylist"
  radioPlaylist.clear();

  // In this for loop, I'm using "".asMap().entries""
  // Be cause it is going to return me:
  // radioStation.value (containing the object RadioStationInfo)
  // radioStation.key (containing the object position in this loop)
  // This way, I will be able to make index comparison
  // E.g: If this obj index is equal to index from the function parameter...
  // Do this...
  for (var radioStation in radioStationCountryList.asMap().entries) {
    String radioStationUrl = radioStation.value.radioStationUrl;

    final mediaItem = MediaItem(
      id: radioStation.value.radioStationId,
      // album: metadata?.albumName ?? AppLocalizations.of(context)!.unknown_album,

      // Using the name of the file as the title by default
      title: radioStation.value.radioStationName,
      album: radioStation.value.radioStationLocation,
      // artist: metadata?.albumArtistName ?? AppLocalizations.of(context)!.unknown_artist,
      artUri: Uri.file(notificationPlayerAlbumArt.path),
      extras: {
        "playedFromCountryRoute": radioStation.value.radioStationCountry
            .toString(),
        "playedFromRoute": radioRoute.toString(),
      },
    );

    radioPlaylist.add(
      AudioSource.uri(Uri.parse(radioStationUrl), tag: mediaItem),
    );

    // I'm accessing the current radioStation index through ""radioStation.key""
    // This way, I'm gonna be able to make comparison
    //
    // If radioStation is the same from index, update:
    // the station name and, location and currentRadioStationCountryStreaming
    // and update screens...
    // This will avoid displaying empty strings on title and location
    if (radioStation.key == index) {
      currentRadioStationCountryStreaming = radioStation
          .value
          .radioStationCountry
          .toString();
      currentRadioStationName = radioStation.value.radioStationName;
      currentRadioStationLocation = radioStation.value.radioStationLocation;
    }
  }

  // Stop radioPlayer before loading the new radio list to force
  // mediaItem to update the notification player information
  //
  // Note: I'm not using (await radioPlayer.stop();) because
  // It stops the player after tapping the selected radio station
  radioPlayer.stop();

  try {
    // Load the playlist
    await radioPlayer.setAudioSources(
      radioPlaylist,
      initialIndex: index,
      initialPosition: Duration.zero, // Load each item just in time
      // Customise the shuffle algorithm
      preload: true,
    );

    radioPlayer.play();

    if (radioRoute == RadioRoute.favorites) {
      for (RadioStationInfo station in allRadioStationCountryList) {
        if (station.radioStationName ==
                radioStationCountryList[index].radioStationName &&
            station.radioStationLocation ==
                radioStationCountryList[index].radioStationLocation) {
          station.radioStationStatus = RadioStationConnectionStatus.online;

          stationStatusError.remove(station);
        }
      }
    } else {
      radioStationCountryList[index].radioStationStatus =
          RadioStationConnectionStatus.online;

      stationStatusError.remove(radioStationCountryList[index]);
    }
  } catch (e) {
    if (radioRoute == RadioRoute.favorites) {
      if (!await checkStreamUrl(
        radioStationCountryList[index].radioStationUrl,
      )) {
        for (RadioStationInfo station in allRadioStationCountryList) {
          if (station.radioStationName ==
                  radioStationCountryList[index].radioStationName &&
              station.radioStationLocation ==
                  radioStationCountryList[index].radioStationLocation) {
            station.radioStationStatus = RadioStationConnectionStatus.error;

            stationStatusError.add(station);

            errorToFetchRadioStation(index);
            if (context.mounted) {
              errorToFetchRadioStationCard(context, station.radioStationName);
            }
            if (context.mounted) {
              await turnOffRadioStation();
            }
          }
          await updateRadioScreensNotifier();
        }
      }
    } else {
      if (!await checkStreamUrl(
        radioStationCountryList[index].radioStationUrl,
      )) {
        radioStationCountryList[index].radioStationStatus =
            RadioStationConnectionStatus.error;

        stationStatusError.add(radioStationCountryList[index]);

        errorToFetchRadioStation(index);
        if (context.mounted) {
          errorToFetchRadioStationCard(
            context,
            radioStationCountryList[index].radioStationName,
          );
        }
        if (context.mounted) {
          await turnOffRadioStation();
        }
        await updateRadioScreensNotifier();
      }
    }

    // debugPrint('Error to load radio station: $e');
  }
  updateRadioScreensNotifier();
}

Future<void> playSearchedRadioStation({
  required RadioRoute radioRoute,
  required BuildContext context,
  required int index,
  required List<RadioStationInfo> searchedRadioStationCountryList,
}) async {
  // Save the song current duration, if the music player playlist is not empty
  if (audioPlayer.audioSources.isNotEmpty) {
    // Save music player current duration
    await AppDatabase.instance.saveMediaCurrentDurationState(
      currentDuration: currentMediaDurationPosition.inSeconds.toInt(),
    );
  }
  // Stop player clean playlist and reset media player UI variables
  await clearPlaylist();

  // Restore media player state
  await AppDatabase.instance.initRestorePlayerPersistState();

  // Save radio state
  await AppDatabase.instance.saveRadioState(
    route: radioRoute,
    stationList: searchedRadioStationCountryList,
    streamingIndex: index,
  );

  // If the current radio station country index is the same as the last radio country
  // Check the new index is different, if so, the radio player event listener is warned to be updated
  if (index == currentRadioIndex &&
      searchedRadioStationCountryList[index].radioStationId !=
          currentRadioStationID) {
    canUpdateRadioCurrentIndex = true;
  } else {
    canUpdateRadioCurrentIndex = false;
  }

  // Save the currentRadioStationCountryList
  currentRadioStationCountryList = searchedRadioStationCountryList;

  // ============================================
  // Fix: Now, when the user turns off the radio by tapping the ( Power on / off ) button,
  // if the user tries tap on the same index the radio was playing before being turned off
  // the Aurora tab bar will be enabled again on the current active tab.

  // Saving the radio's RadioCountries.country (country name) tapped index
  currentRadioStationCountryStreaming = currentRadioStationCountryList[index]
      .radioStationCountry
      .toString();

  // Update the radio tab bar
  radioCountriesTabBarNotifier();
  // ============================================

  if (streamRecorder.isRecording) {
    streamRecorder.stopRecording();
    if (context.mounted) {
      showRadioPlaybackSpeedWarningSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.radio_recording,
        message: AppLocalizations.of(
          context,
        )!.radio_recording_saved_successfully,
      );
    }
  }

  stationHasBeenSearched = true;
  radioPlayer.setSpeed(1.0);
  // isRadioPaused = false;
  // currentRadioIndex = 0;

  // Set the currentRadioStationID to avoid StreamBuilder won't updating the listview
  currentRadioStationID = searchedRadioStationCountryList[index].radioStationId;

  turnOnRadioStation();

  // Clear and re-add all the radio_player stations to the "radioPlaylist"
  radioPlaylist.clear();

  for (final station in searchedRadioStationCountryList) {
    final mediaItem = MediaItem(
      id: station.radioStationId,
      // album: metadata?.albumName ?? "",

      // Using the name of the file as the title by default
      title: station.radioStationName,
      album: station.radioStationLocation,
      // artist: metadata?.albumArtistName ?? "",
      artUri: Uri.file(notificationPlayerAlbumArt.path),
      extras: {
        "playedFromCountryRoute": station.radioStationCountry.toString(),
        "playedFromRoute": radioRoute.toString(),
      },
    );

    radioPlaylist.add(
      AudioSource.uri(Uri.parse(station.radioStationUrl), tag: mediaItem),
    );
  }

  try {
    // Load the playlist
    await radioPlayer.setAudioSources(
      radioPlaylist,
      initialIndex: index,
      initialPosition: Duration.zero, // Load each item just in time
      // Customise the shuffle algorithm
      preload: true,
    );

    radioPlayer.play();
    searchedRadioStationCountryList[index].radioStationStatus =
        RadioStationConnectionStatus.online;
  } catch (e) {
    if (!await checkStreamUrl(
      searchedRadioStationCountryList[index].radioStationUrl,
    )) {
      searchedRadioStationCountryList[index].radioStationStatus =
          RadioStationConnectionStatus.error;
      errorToFetchRadioStation(index);
      if (context.mounted) {
        errorToFetchRadioStationCard(
          context,
          searchedRadioStationCountryList[index].radioStationName,
        );
      }
      if (context.mounted) {
        await turnOffRadioStation();
      }
      await updateRadioScreensNotifier();
    }

    // debugPrint('Error to load radio station: $e');
  }
}

Future<void> radioPlayOrPause({
  required BuildContext context,
  required List<RadioStationInfo> radioStationCountryList,
}) async {
  if (radioPlayer.audioSources.isNotEmpty) {
    if (streamRecorder.isRecording) {
      streamRecorder.stopRecording();
      showRadioPlaybackSpeedWarningSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.radio_recording,
        message: AppLocalizations.of(
          context,
        )!.radio_recording_saved_successfully,
      );
    }

    if (isRadioPaused == false) {
      // isRadioPaused = true;
      await radioPlayer.pause();
      currentRadioStationWasPaused = true;
    } else if (isRadioPaused == true) {
      // isRadioPaused = false;
      await radioPlayer.play();
    }
  }
}

Future<void> reLoadRatioStationCurrentIndex(BuildContext context) async {
  // Turn off radio station if there is no internet connection

  if (!await hasInternet()) {
    if (context.mounted) {
      noInternetConnectionSnackBar(context);
    }

    if (isRadioOn) {
      await turnOffRadioStation();
    }

    return;
  }

  // Prevent to make multiple calls before the radioPlayer
  // finishes the ProcessingState.loading, this will prevent
  // the error: Unhandled Exception: UnimplementedError: dispose() has not been implemented.
  if (radioPlayer.processingState == ProcessingState.loading ||
      radioPlayer.processingState == ProcessingState.buffering) {
    return;
  }

  if (streamRecorder.isRecording) {
    streamRecorder.stopRecording();
    if (context.mounted) {
      showRadioPlaybackSpeedWarningSnackBar(
        context: context,
        text: AppLocalizations.of(context)!.radio_recording,
        message: AppLocalizations.of(
          context,
        )!.radio_recording_saved_successfully,
      );
    }
  }

  radioPlayer.setSpeed(1.0);
  // isRadioPaused = false;
  turnOnRadioStation();
  // await clearPlaylist();

  // Clear and re-add all the radio_player stations to the "radioPlaylist"
  radioPlaylist.clear();

  final mediaItem = MediaItem(
    id: currentRadioStationID,
    // album: metadata?.albumName ?? "",

    // Using the name of the file as the title by default
    title: currentRadioStationName,
    album: currentRadioStationLocation,
    // artist: metadata?.albumArtistName ?? AppLocalizations.of(context)!.unknown_artist,
    artUri: Uri.file(notificationPlayerAlbumArt.path),
    extras: {
      "playedFromCountryRoute": currentRadioStationCountryStreaming,
      "playedFromRoute": currentRadioRoute,
    },
  );

  radioPlaylist.add(
    AudioSource.uri(Uri.parse(currentRadioIndexUrl), tag: mediaItem),
  );

  try {
    // Load the playlist
    await radioPlayer.setAudioSources(
      radioPlaylist,
      initialIndex: 0,
      initialPosition: Duration.zero, // Load each item just in time
      // Customise the shuffle algorithm
      preload: true,
    );

    radioPlayer.play();

    // Combine two lists into one and iterate over and search for the current
    // radio_player url in two lists [radioStationList and foundStations]
    // to toggle the radio_player online signal icon
    for (RadioStationInfo station in [
      ...allRadioStationCountryList,
      ...foundStations,
    ]) {
      String stationUrl = station.radioStationUrl;
      if (stationUrl.contains(currentRadioIndexUrl)) {
        station.radioStationStatus = RadioStationConnectionStatus.online;
      }
    }
  } catch (e) {
    if (!await checkStreamUrl(currentRadioIndexUrl)) {
      // Combine two lists into one and iterate over and search for the current
      // radio_player url in two lists [radioStationList and foundStations]
      // to toggle the radio_player offline signal icon
      for (RadioStationInfo station in [
        ...allRadioStationCountryList,
        ...foundStations,
      ]) {
        String stationId = station.radioStationUrl;
        if (stationId.contains(currentRadioIndexUrl)) {
          station.radioStationStatus = RadioStationConnectionStatus.error;
        }
      }

      if (context.mounted) {
        errorToFetchRadioStationCard(context, currentRadioStationName);
      }
      if (context.mounted) {
        await turnOffRadioStation();
      }
      await updateRadioScreensNotifier();
    }
  }
}

Future<RadioStationInfo?> returnRadioStationAsModel({
  required String radioName,
  required radioLocation,
}) async {
  for (RadioStationInfo station in allRadioStationCountryList) {
    if (station.radioStationName == radioName &&
        station.radioStationLocation == radioLocation) {
      return station;
    }
  }
  return null;
}

Future<void> loadRadioStationsFromDB() async {
  final results = await Future.wait([
    // Run both at the same time:
    AppDatabase.instance.getRadiosByCountry(RadioCountries.brazil),
    AppDatabase.instance.getRadiosByCountry(RadioCountries.canada),
    AppDatabase.instance.getRadiosByCountry(RadioCountries.australia),
    AppDatabase.instance.getRadiosByCountry(RadioCountries.unitedKingdom),
    AppDatabase.instance.getRadiosByCountry(RadioCountries.unitedStates),
  ]);

  radioStationListBrazil = results[0];
  radioStationListCanada = results[1];
  radioStationListAustralia = results[2];
  radioStationListUnitedKingdom = results[3];
  radioStationListUnitedStates = results[4];

  // await Future.wait([
  //   // Loading radio stations from db to memory by filtering by enum
  //
  //   AppDatabase.instance
  //       .getRadiosByCountry(RadioCountries.brazil)
  //       .then((value) => radioStationListBrazil = value),
  //
  //   AppDatabase.instance
  //       .getRadiosByCountry(RadioCountries.canada)
  //       .then((value) => radioStationListCanada = value),
  //
  //   AppDatabase.instance
  //       .getRadiosByCountry(RadioCountries.australia)
  //       .then((value) => radioStationListAustralia = value),
  //
  //   AppDatabase.instance
  //       .getRadiosByCountry(RadioCountries.unitedKingdom)
  //       .then((value) => radioStationListUnitedKingdom = value),
  //
  //   AppDatabase.instance
  //       .getRadiosByCountry(RadioCountries.unitedStates)
  //       .then((value) => radioStationListUnitedStates = value),
  // ]);
}
