import 'dart:async';

import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';

// Stream controllers

StreamController<void> currentMediaNameStreamController =
    StreamController<void>.broadcast();

StreamController<void> clearPlaybackQueueStreamController =
    StreamController<void>.broadcast();

StreamController<void> repeatModeStreamController =
    StreamController<void>.broadcast();

StreamController<void> systemVolumeStreamController =
    StreamController<void>.broadcast();

StreamController<bool> hideMiniPlayerBottomSheetStreamController =
    StreamController<bool>.broadcast();

StreamController<void> rebuildPlaybackQueueLengthController =
    StreamController<void>.broadcast();

StreamController<void> rebuildMediaListScreenStreamController =
    StreamController<void>.broadcast();

StreamController<FetchingMedia> rebuildHomePageFolderListStreamController =
    StreamController<FetchingMedia>.broadcast();

StreamController<void> rebuildSpeedRateBottomSheetStreamController =
    StreamController<void>.broadcast();

StreamController<Searching> isSearchingMediaStreamController =
    StreamController<Searching>.broadcast();

StreamController<bool> isSearchTypingStreamController =
    StreamController<bool>.broadcast();

StreamController<void> currentMediaNavigationRouteStreamController =
    StreamController<void>.broadcast();

StreamController<void> rebuildFavoriteScreenStreamController =
    StreamController<void>.broadcast();

StreamController<void> rebuildPlaylistScreenStreamController =
    StreamController<void>.broadcast();

StreamController<FetchingMedia> rebuildMultiSelectionScreenStreamController =
    StreamController<FetchingMedia>.broadcast();

StreamController<void> flutterSoundPlayerOnMediaChangeStreamController =
    StreamController<void>.broadcast();

StreamController<void> sleepTimerSnackBarStreamController =
    StreamController<void>.broadcast();

StreamController<bool> showSleepTimerPlayerScreenIconStreamController =
    StreamController<bool>.broadcast();

StreamController<void> sleepTimerPlayerScreenIconCountDownStreamController =
    StreamController<void>.broadcast();

StreamController<void> isMediaFavoriteToggleStreamController =
    StreamController<void>.broadcast();

StreamController<void> blockListBottomSheetStreamController =
    StreamController<void>.broadcast();

StreamController<void> currentMediaDurationPositionStreamController =
    StreamController<void>.broadcast();

StreamController<void> currentMediaTotalDurationStreamController =
    StreamController<void>.broadcast();

// Streams Notifiers Functions
void currentMediaTotalDurationNotifier() {
  currentMediaTotalDurationStreamController.sink.add(null);
}

void currentMediaDurationPositionNotifier() {
  currentMediaDurationPositionStreamController.sink.add(null);
}

void isSearchTypingNotifier(bool value) {
  isSearchTypingStreamController.sink.add(value);
}

void isSearchingMediaNotifier(Searching value) {
  isSearchingMediaStreamController.sink.add(value);
}

void rebuildSpeedRateBottomSheetNotifier() {
  rebuildSpeedRateBottomSheetStreamController.sink.add(null);
}

void rebuildHomePageFolderListNotifier(FetchingMedia value) {
  rebuildHomePageFolderListStreamController.sink.add(value);
}

Future<void> rebuildMediaListScreenNotifier() async {
  rebuildMediaListScreenStreamController.sink.add(null);
}

void rebuildPlaybackQueueLengthNotifier() {
  rebuildPlaybackQueueLengthController.sink.add(null);
}

void clearPlaybackQueueNotifier() {
  audioPlayer.stop();
  mediaIsPlaying = false;
  clearPlaybackQueueStreamController.sink.add(null);
}

void currentMediaNameNotifier() {
  currentMediaNameStreamController.sink.add(null);
}

void repeatModeNotifier() {
  repeatModeStreamController.sink.add(null);
}

void systemVolumeNotifier() {
  systemVolumeStreamController.sink.add(null);
}

Future<void> hideMiniPlayerNotifier(bool value) async {
  hideMiniPlayerBottomSheetStreamController.sink.add(value);
}

Future<void> currentMediaNavigationRouteNotifier() async {
  currentMediaNavigationRouteStreamController.sink.add(null);
}

Future<void> rebuildFavoriteScreenNotifier() async {
  rebuildFavoriteScreenStreamController.sink.add(null);
}

Future<void> rebuildPlaylistScreenNotifier() async {
  rebuildPlaylistScreenStreamController.sink.add(null);
}

void rebuildMultiSelectionScreenNotifier(FetchingMedia value) {
  rebuildMultiSelectionScreenStreamController.sink.add(value);
}

void flutterSoundPlayerOnMediaChangeNotifier() {
  flutterSoundPlayerOnMediaChangeStreamController.sink.add(null);
}

void sleepTimerSnackBarNotifier() {
  sleepTimerSnackBarStreamController.sink.add(null);
}

void showSleepTimerPlayerScreenIconNotifier(bool value) {
  showSleepTimerPlayerScreenIconStreamController.sink.add(value);
}

void sleepTimerPlayerScreenIconCountDownNotifier() {
  sleepTimerPlayerScreenIconCountDownStreamController.sink.add(null);
}

void isMediaFavoriteToggleNotifier() {
  isMediaFavoriteToggleStreamController.sink.add(null);
}

void blockListBottomSheetNotifier() {
  blockListBottomSheetStreamController.sink.add(null);
}
