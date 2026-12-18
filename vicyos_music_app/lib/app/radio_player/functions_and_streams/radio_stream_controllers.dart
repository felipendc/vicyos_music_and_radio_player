import 'dart:async';

import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';

// Streams
StreamController<bool> hideMiniRadioPlayerStreamController =
    StreamController<bool>.broadcast();

StreamController<void> radioShuffleModeStreamController =
    StreamController<void>.broadcast();

StreamController<void> switchingToRadioStreamController =
    StreamController<void>.broadcast();

StreamController<void> updateRadioScreensStreamController =
    StreamController<void>.broadcast();

StreamController<bool> showStreamRecordingTimerStreamController =
    StreamController<bool>.broadcast();

StreamController<void> updateStreamRecordProgressStreamController =
    StreamController<void>.broadcast();

StreamController<void> tenSecLoopStreamController =
    StreamController<void>.broadcast();

StreamController<void> animateRadioPowerButtonDemoStreamController =
    StreamController<void>.broadcast();

StreamController<void> radioCountriesNavBarStreamController =
    StreamController<void>.broadcast();

StreamController<void> radioCountriesNavBarScrollStreamController =
    StreamController<void>.broadcast();

StreamController<void> isFavoriteRadioStationStreamController =
    StreamController<void>.broadcast();

StreamController<RadioRoute> heartBeatEffectStreamController =
    StreamController<RadioRoute>.broadcast();

StreamController<void> heartBeatEffectIAPStreamController =
    StreamController<void>.broadcast();

StreamController<void> radioStationsInternalTestingStreamController =
    StreamController<void>.broadcast();

// ================================

void radioStationsInternalTestingNotifier() {
  radioStationsInternalTestingStreamController.sink.add(null);
}

void heartBeatEffectIAPNotifier() {
  heartBeatEffectIAPStreamController.sink.add(null);
}

void heartBeatEffectNotifier(RadioRoute value) {
  heartBeatEffectStreamController.sink.add(value);
}

void isFavoriteRadioStationNotifier() {
  isFavoriteRadioStationStreamController.sink.add(null);
}

void radioCountriesNavBarScrollNotifier() {
  radioCountriesNavBarScrollStreamController.sink.add(null);
}

void radioCountriesTabBarNotifier() {
  radioCountriesNavBarStreamController.sink.add(null);
}

void animateRadioPowerButtonDemoNotifier() {
  animateRadioPowerButtonDemoStreamController.sink.add(null);
}

void tenSecLoopNotifier() {
  tenSecLoopStreamController.sink.add(null);
}

void hideMiniRadioPlayerNotifier(bool value) {
  hideMiniRadioPlayerStreamController.sink.add(value);
}

void radioShuffleModeNotifier() {
  radioShuffleModeStreamController.sink.add(null);
}

void switchingToRadioNotifier() {
  switchingToRadioStreamController.sink.add(null);
}

Future<void> updateRadioScreensNotifier() async {
  updateRadioScreensStreamController.add(null);
}

Future<void> showStreamRecordingTimerNotifier(bool value) async {
  showStreamRecordingTimerStreamController.sink.add(value);
}

Future<void> updateStreamRecorderProgressNotifier() async {
  updateStreamRecordProgressStreamController.sink.add(null);
}
