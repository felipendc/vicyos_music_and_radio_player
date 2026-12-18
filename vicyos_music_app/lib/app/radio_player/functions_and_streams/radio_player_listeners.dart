import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/has_internet.dart';
import 'package:vicyos_music/app/radio_player/screens/main_radio_player_screen.dart';
import 'package:vicyos_music/app/radio_player/screens/radio_station_main_screen.dart';
import 'package:vicyos_music/app/radio_player/widgets/show_radio_top_message.dart';
import 'package:vicyos_music/app/search_bar_handler/search_songs_stations_handler.dart';
import 'package:vicyos_music/app/services/audio_output_service.dart';
import 'package:vicyos_music/app/view/screens/tablet_main_player_screen.dart';
import 'package:vicyos_music/database/database.dart';

void radioPlayerStreamListeners() {
  // Update radio_player stations list screen only when the current index
  // changes or when the boolean canUpdateRadioCurrentIndex is true
  int? lastRadioIndex;
  radioPlayer.playbackEventStream.listen((event) async {
    if (lastRadioIndex != event.currentIndex || canUpdateRadioCurrentIndex) {
      currentRadioIndex = event.currentIndex ?? 0;
      lastRadioIndex = currentRadioIndex;

      // Before updating the radio current index to the database verify if the
      // radio is on to prevent forcing it to reset de index to 0
      // Because when the radio state becomes ProcessingState.idle, it resets the index to 0
      // If happens when the player is initiated...
      // But then the radio state becomes ide, I manually turned the radio off, before it resets the player index
      // That's right, I verify it the radio is not turned off
      if (isRadioOn) {
        // Save radio state index position
        await AppDatabase.instance.updateStreamingIndex(currentRadioIndex);
      }

      // Turn canUpdateRadioCurrentIndex to false to avoid the screen to be updated all the time
      // It is only needed the functions:
      // "playSearchedRadioStation" and "playRadioStation" are called
      canUpdateRadioCurrentIndex = false;
    }

    //------ UPDATE THE CONNECTION STATUS TO ONLINE TO ALL OF THE LISTS -------------
    if (radioPlayer.playing) {
      // Combine two lists into one and iterate over and search for the current
      // radio_player url in two lists [radioStationList and foundStations]
      // to toggle the radio_player offline signal icon
      for (RadioStationInfo station in [
        ...allRadioStationCountryList,
        ...foundStations,
      ]) {
        String stationUrl = station.radioStationUrl;
        if (stationUrl == currentRadioIndexUrl) {
          station.radioStationStatus = RadioStationConnectionStatus.online;

          stationStatusError.remove(station);
          // isFavoriteRadioStationNotifier();
        }
      }
    }
    //----------------------------------

    // Getting the Radio current MediaItem id, title and album
    final mediaItem = radioPlayer.sequenceState.currentSource?.tag;
    if (mediaItem is MediaItem) {
      currentRadioRoute = mediaItem.extras?['playedFromRoute'];

      if (mediaItem.title != currentRadioStationName) {
        // Getting the current station info
        currentRadioStationName = mediaItem.title;
        currentRadioStationLocation = mediaItem.album!;
        currentRadioStationID = mediaItem.id;

        // Accessing the enum playedFromCountryRoute from MediaItem extras
        currentRadioStationCountryStreaming =
            mediaItem.extras?['playedFromCountryRoute'];

        //debugPrint("CURRENT INDEX ID $currentIndex: ${mediaItem.id}");
        //debugPrint("Title: ${mediaItem.title}");
        //debugPrint("Artist: ${mediaItem.artist}");

        // Updates the radio reladed screens
        radioCountriesTabBarNotifier();
        updateRadioScreensNotifier();
        isFavoriteRadioStationNotifier();
      }
    }

    // Player states (playing, pausing and stopped)
    if (event.processingState == ProcessingState.idle) {
      // Stopped
      isRadioPlaying = false;
      isRadioPaused = false;
      isRadioStopped = true;
    } else if (radioPlayer.playing) {
      // Playing
      isRadioPlaying = true;
      isRadioPaused = false;
      isRadioStopped = false;
    } else if (radioPlayer.playing == false &&
        event.processingState == ProcessingState.ready) {
      // Paused
      isRadioPlaying = false;
      isRadioPaused = true;
      isRadioStopped = false;
    }
  });

  // Get the current radio_player station uri to be able to re-load the current station
  radioPlayer.sequenceStateStream.listen((sequenceState) {
    final currentSource = sequenceState.currentSource;
    if (currentSource is UriAudioSource) {
      currentRadioIndexUrl = currentSource.uri.toString();
    }
  });

  // Check for playback errors, display the error and add the broken signal icon:
  final mainRadioScreenContextKey = mainRadioScreenKey.currentContext;
  final mainRadioPlayerViewContextKey = mainRadioPlayerViewKey.currentContext;
  final mainPlayerViewTabletContextKey = mainPlayerViewTabletKey.currentContext;

  radioPlayer.playerStateStream.listen((radioState) async {
    // Stop recoding the radio stream when the radio is paused or stopped
    if (!radioState.playing &&
            radioState.processingState == ProcessingState.ready ||
        !radioState.playing &&
            radioState.processingState == ProcessingState.idle) {
      if (streamRecorder.isRecording) {
        streamRecorder.stopRecording();
      }
    }

    // Pause PlayerPreview if the main radioPlayer is playing
    // to avoid simultaneous audio playback
    if (audioPlayerPreview.state.toString() == "PlayerState.playing" &&
        radioState.playing == true) {
      audioPlayerPreview.pause();
    }

    // Pause flutterSoundPlayer when main player starts playing
    if (flutterSoundPlayer.isPlaying && radioState.playing == true) {
      flutterSoundPlayer.pausePlayer();
    }

    // If the user's device has no connection to the internet, show a snack bar and turn off radio
    if (radioState.processingState == ProcessingState.idle) {
      if (!await hasInternet()) {
        // Combine two lists into one and iterate over and search for the current
        // radio_player url in two lists [radioStationList and foundStations]
        // to toggle the radio_player offline signal icon
        for (RadioStationInfo station in [
          ...allRadioStationCountryList,
          ...foundStations,
        ]) {
          String stationUrl = station.radioStationUrl;
          if (stationUrl == currentRadioIndexUrl) {
            station.radioStationStatus = RadioStationConnectionStatus.error;

            stationStatusError.add(station);
            isFavoriteRadioStationNotifier();
          }
        }

        // Show a Snack-bar warning the user that there is no internet connection
        if (mainRadioScreenContextKey != null &&
            mainRadioScreenContextKey.mounted) {
          noInternetConnectionSnackBar(mainRadioScreenContextKey);
        }
        if (mainRadioPlayerViewContextKey != null &&
            mainRadioPlayerViewContextKey.mounted) {
          noInternetConnectionSnackBar(mainRadioPlayerViewContextKey);
        }
        if (mainPlayerViewTabletContextKey != null &&
            mainPlayerViewTabletContextKey.mounted) {
          noInternetConnectionSnackBar(mainPlayerViewTabletContextKey);
        }
      }

      // If the radio is on, turn it off because there is no internet connection
      if (isRadioOn) {
        await turnOffRadioStation();
      }
    }
  });

  // Checking audio output route changes
  // and update the volume slider
  final AudioOutputService audioService = AudioOutputService();
  audioService.listen(
    (event) async {
      await getCurrentVolume();

      // For testing:
      // debugPrint('Received from Android: $event');
      // if (event is List) {
      //   for (var d in event) {
      //     debugPrint(
      //         'Device ${d['name']} ${d['type']} kind:${d['kind']} id:${d['id']}');
      //     debugPrint("The device ${d['name']} has been ${d['type']}");
      //   }
      // } else if (event is Map) {
      //   debugPrint('Output: ${event['output']}, action: ${event['action']}');
      // } else {
      //   debugPrint('Event: $event');
      // }
    },
    onError: (err) {
      // debugPrint('audio chanel error: $err');
    },
  );
}
