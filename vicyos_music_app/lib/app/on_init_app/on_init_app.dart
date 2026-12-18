import 'package:audioplayers/audioplayers.dart' as audio_players;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/lifecycle_handler/app_lifecycle_handler.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_listeners.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_player_listeners.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/radio_scrollbar/scroll_controller.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/sleep_timer/sleep_countdown_timer.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/database/database.dart';

Future<void> onInitPlayer() async {
  // Init In-App Purchase
  await IAPService().init();

  // Check Android version
  checkAndroidSDKVersion();

  // Init Ratio Station Countries navbar
  radioCountriesTabScrollListener();

  // Volume Control Listener
  initVolumeControl();

  // flutterSoundPlayer init
  await flutterSoundPlayer.openPlayer();

  // Media Preview Player.
  audioPlayerPreview = audio_players.AudioPlayer();
  audioPlayerPreview.setReleaseMode(audio_players.ReleaseMode.stop);
  audioPlayerPreviewEventStateStreamNotifier();
  audioPlayerPreviewListener();

  //============================================================================
  // Restore radio stations, if local upgrading status hasn't been successful
  //============================================================================
  // Load it first to avoid late variable errors
  final RadioUpgradingStatus radioUpgradingStatus = await AppDatabase.instance
      .getRadioUpgradingStatus();

  if (radioUpgradingStatus == RadioUpgradingStatus.upgrading ||
      radioUpgradingStatus == RadioUpgradingStatus.error) {
    await AppDatabase.instance.restoreRadioStation();
  } else {
    // Loading radio stations from db to memory by filtering by enum
    await loadRadioStationsFromDB();
  }
  //============================================================================

  // Radio Player
  radioPlayer = AudioPlayer();
  radioPlayer.setLoopMode(LoopMode.all);
  radioPlayerStreamListeners();

  // Music Player
  audioPlayer = AudioPlayer();
  audioPlayer.setLoopMode(LoopMode.all);
  audioPlayerStreamListeners();

  // Set the default Media Notification Background
  await defaultAlbumArt();

  // Init current media name listener
  preLoadMediaName();

  // Sleep Timer
  sleepTimer = CountdownTimer();

  // Init JustAudioBackground
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
    androidNotificationChannelName: 'Vicyos Music',
    androidNotificationOngoing: true,
  );

  // First remove all the blocked media from the persist playlist state
  await AppDatabase.instance.removeBlockedMediaFromPersistPlaylist();

  // Run both at the same time:
  await Future.wait([
    // Restore media player state
    AppDatabase.instance.initRestorePlayerPersistState(),

    // Sync favorite radio stations and URLs
    AppDatabase.instance.syncFavoriteStationsWithList(),

    // Sync the Radio Persist State: Stations and IDs
    AppDatabase.instance.syncRadioPersistState(),
  ]);

  // App life cycle
  AppLifecycleHandler().init(
    onInactive: () async {
      // Update the media current duration state when the player is playing
      await AppDatabase.instance.saveMediaCurrentDurationState(
        currentDuration: currentMediaDurationPosition.inSeconds,
      );
    },

    onBackground: () async {
      // Update the media current duration state when the player is playing
      await AppDatabase.instance.saveMediaCurrentDurationState(
        currentDuration: currentMediaDurationPosition.inSeconds,
      );
    },

    onForeground: () {
      systemStatusAndNavigationBarMainTheme();
      // print("Foreground");
    },
  );
}
