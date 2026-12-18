import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audioplayers/audioplayers.dart' as audio_players;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sound/public/flutter_sound_player.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/sleep_timer/sleep_countdown_timer.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';
import 'package:volume_controller/volume_controller.dart';

import 'music_player_listeners.dart';

// Use it as String (NavigationButtons.favorites.toString())
enum NavigationButtons { video, music, favorites, playlists, none }

enum CurrentLoopMode { all, one, shuffle, off }

enum MediaTypeFilter { audioOnly, videoOnly, audioAndVideo, none }

enum FetchingMedia {
  fetching,
  done,
  permissionDenied,
  noMediaFilesFound,
  blocklistIsNotEmpty,
  nullValue,
}

enum LoadingScreenStatus { loading, finished }

// Set favorite screen default listview
LoadingScreenStatus favoriteScreenStatus = LoadingScreenStatus.finished;

// Set playlist screen default listview
LoadingScreenStatus playlistScreenStatus = LoadingScreenStatus.finished;

//
bool loadedFromPlayerState = true;

//
bool isAndroid13orUp = false;

//
bool userDeviceHasNoMediaFiles = false;

// From audioPlayer.listener
String mediaCurrentRouteType = "NavigationButtons.none";

// Manual listener only when playlist is empty
String activeNavigationButton = "NavigationButtons.none";

// From the Multi Selection Screen
Set<MediaInfo> selectedItemsFromMultiselectionScreen = <MediaInfo>{};
List<MediaInfo> mediaModelListGlobal = [];

// It will be initiated by the listener in the main()
late bool isPlayerPreviewPlaying;

// If the user added media to to an empty playlist when they were using the players preview
// play the media after closing the players preview bottom sheet or screen
bool playAfterClosingPlayersPreview = false;

bool isMultiSelectionScreenOpen = false;
String playingFromPlaylist = "";
bool appSettingsWasOpened = false;
CurrentLoopMode currentLoopMode = CurrentLoopMode.all;
final TextEditingController searchBoxController = TextEditingController();
bool mainPlayerIsOpen = false;
late bool audioPlayerWasPlaying;
bool noDeviceMusicFolderFound = false;
bool isMediaPreviewBottomSheetOpen = false;
String currentFolderPath = ""; //""The media folder will be displayed here...";
String currentMediaFullPath = '';
int playbackQueueLength = 0;
String currentLoopModeIcon = 'assets/img/repeat_mode/repeat_all.png';
late double volumeSliderValue;
String currentMediaAlbumName = ""; //""Unknown Album";
String currentMediaName = ""; //""The playlist is empty";
Duration currentMediaDurationPosition = Duration.zero;
Duration currentMediaTotalDuration = Duration.zero;
double sleekCircularSliderPosition = 0.0;
double sleekCircularSliderDuration = 100.0;
String currentMediaArtistName = ""; //""Unknown Artist";
late final File notificationPlayerAlbumArt;
bool mediaIsPlaying = false;
bool isStopped = false;
int currentIndex = 0;
bool firstMediaIndex = true;
bool lastMediaIndex = false;
bool penultimateMediaIndex = false;
Duration currentPosition = Duration.zero;
String currentLoopModeLabel = ""; //"Repeat: All";
late AudioPlayer audioPlayer;
late final MediaItem mediaItem;
final playlist = <AudioSource>[];

// Player for Preview
late audio_players.AudioPlayer audioPlayerPreview;
Duration currentMediaDurationPositionPreview = Duration.zero;
Duration currentMediaTotalDurationPreview = Duration.zero;
double sleekCircularSliderPositionPreview = 0.0;
double sleekCircularSliderDurationPreview = 100.0;

// FlutterSoundPlayer
final FlutterSoundPlayer flutterSoundPlayer = FlutterSoundPlayer();

// Sleep Timer
late CountdownTimer sleepTimer;
// Functions

// Check the device type
bool deviceTypeIsTablet() => (deviceType == DeviceType.tablet);

bool deviceTypeIsSmartphone() => (deviceType == DeviceType.smartphone);

String getMediaFullPath(String mediaPath) {
  // Try to correctly interpret the path
  Uri uri = Uri.parse(mediaPath);
  mediaPath = uri.toString();

  // Decode special characters like %20
  String decodedPath = Uri.decodeFull(mediaPath);

  // Check if the string starts with "file:///" and remove it
  if (decodedPath.startsWith("file:///")) {
    return decodedPath.substring(7);
  }
  return decodedPath;
}

Future<void> getCurrentVolume() async {
  double currentVolume = await VolumeController.instance.getVolume();
  volumeSliderValue = (currentVolume * 100);
  systemVolumeNotifier();
}

void initVolumeControl() async {
  VolumeController.instance.addListener((volume) {
    volumeSliderValue = volume * 100;
    systemVolumeNotifier();
  });

  // Set the volume system volume UI to be hidden
  VolumeController.instance.showSystemUI = false;
}

void setVolume(double value) {
  // Set the volume
  double volume = value / 100;
  VolumeController.instance.setVolume(volume);
}

void setVolumeJustAudio(double value) {
  // Set the just_audio player volume
  double volume = value / 100;
  audioPlayer.setVolume(volume);
  VolumeController.instance.setVolume(audioPlayer.volume);
}

Future<void> defaultAlbumArt() async {
  // Load the image asset as a Uri
  final ByteData imageData = await rootBundle.load(
    'assets/img/default_album_art/lofi-woman-album-cover-art_11.png',
  );
  final Uint8List bytes = imageData.buffer.asUint8List();

  // Save the image to a temporary directory
  final tempDir = await getTemporaryDirectory();
  notificationPlayerAlbumArt = await File(
    '${tempDir.path}/default_album_art.png',
  ).writeAsBytes(bytes);
}

Future<void> clearPlaylist() async {
  audioPlayer.stop();
  await audioPlayer.clearAudioSources();
  audioPlayer.audioSources.clear();
  playlist.clear();
  mediaIsPlaying = false;
  currentMediaDurationPosition = Duration.zero;
  currentMediaTotalDuration = Duration.zero;
  sleekCircularSliderPosition = 0.0;

  sleekCircularSliderPosition = Duration.zero.inSeconds.toDouble();
  currentMediaFullPath = "";
  playingFromPlaylist = "";
  currentMediaNameNotifier();
  clearPlaybackQueueNotifier();
  rebuildMediaListScreenNotifier();
  clearPlaybackQueueStreamController.sink.add(null);

  // Get the current playlist index
  playbackQueueLength = audioPlayer.audioSources.length;
  rebuildPlaybackQueueLengthNotifier();

  activeNavigationButton = "NavigationButtons.none"; // Manual attribution
  mediaCurrentRouteType = "NavigationButtons.none"; // Via listener
  currentMediaNavigationRouteNotifier();
  isMediaFavoriteToggleNotifier();

  // Reset player state in the database
  await AppDatabase.instance.resetPlayerStateTable();
}

Future<void> playOrPause(BuildContext context) async {
  if (audioPlayer.audioSources.isEmpty) {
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

    await turnOffRadioStation();
    if (mediaIsPlaying == false) {
      mediaIsPlaying = true;
      isStopped = false;
      audioPlayer.play();
    } else if (mediaIsPlaying == true) {
      mediaIsPlaying = !mediaIsPlaying;
      audioPlayer.pause();
    }
  }
}

void pauseMedia() {
  mediaIsPlaying = false;
  audioPlayer.pause();
}

void stopMedia() {
  mediaIsPlaying = false;
  isStopped = true;
  audioPlayer.stop();
}

Future<void> nextMedia() async {
  await audioPlayer.seekToNext();
  if (currentIndex > 0) {
    firstMediaIndex = false;
  }

  if (currentIndex == audioPlayer.audioSources.length - 1) {
    lastMediaIndex = true;
    // debugPrint('INDEX IS THE LAST');
  } else {
    lastMediaIndex = false;
  }
}

Future<void> previousMedia() async {
  // debugPrint('LIST TOTAL ITEM.${audioPlayer.audioSources.length}');
  if (currentIndex == 0) {
    firstMediaIndex = true;
  }

  if (currentIndex > 0) {
    firstMediaIndex = false;
  }

  await audioPlayer.seekToPrevious();

  if (currentIndex == audioPlayer.audioSources.length - 2) {
    penultimateMediaIndex = true;
  } else {
    penultimateMediaIndex = false;
  }
}

void forward() {
  audioPlayer.position + Duration(seconds: 5) > audioPlayer.duration!
      ? audioPlayer.seek(audioPlayer.duration)
      : audioPlayer.seek(audioPlayer.position + const Duration(seconds: 5));
}

void rewind() {
  audioPlayer.position - Duration(seconds: 5) < Duration.zero
      ? audioPlayer.seek(Duration.zero)
      : audioPlayer.seek(audioPlayer.position - const Duration(seconds: 5));
}

void repeatMode(BuildContext context) async {
  if (currentLoopMode == CurrentLoopMode.all) {
    currentLoopMode = CurrentLoopMode.one;
    repeatModeNotifier();
    audioPlayer.setLoopMode(LoopMode.one);
    currentLoopModeIcon = "assets/img/repeat_mode/repeat_one.png";

    // Save loop mode state
    await AppDatabase.instance.savePlayerLoopModeState(
      currentLoopMode: CurrentLoopMode.one,
    );

    // debugPrint("Repeat: One");
    if (context.mounted) {
      showLoopModeSnackBar(
        context,
        AppLocalizations.of(context)!.repeating_one,
      );
    }
  } else if (currentLoopMode == CurrentLoopMode.one) {
    currentLoopMode = CurrentLoopMode.shuffle;
    repeatModeNotifier();
    audioPlayer.setLoopMode(LoopMode.all);
    audioPlayer.setShuffleModeEnabled(true);
    currentLoopModeIcon = "assets/img/repeat_mode/shuffle_1.png";

    // Save loop mode state
    await AppDatabase.instance.savePlayerLoopModeState(
      currentLoopMode: CurrentLoopMode.shuffle,
    );

    // debugPrint("Repeat: Shuffle");
    if (context.mounted) {
      showLoopModeSnackBar(
        context,
        AppLocalizations.of(context)!.playback_is_shuffled,
      );
    }
  } else if (currentLoopMode == CurrentLoopMode.shuffle) {
    currentLoopMode = CurrentLoopMode.off;
    repeatModeNotifier();
    audioPlayer.setShuffleModeEnabled(false);
    audioPlayer.setLoopMode(LoopMode.off);
    currentLoopModeIcon = "assets/img/repeat_mode/repeat_none.png";

    // Save loop mode state
    await AppDatabase.instance.savePlayerLoopModeState(
      currentLoopMode: CurrentLoopMode.off,
    );

    // debugPrint("Repeat: Off");
    if (context.mounted) {
      showLoopModeSnackBar(
        context,
        AppLocalizations.of(context)!.repeating_off,
      );
    }
  } else if (currentLoopMode == CurrentLoopMode.off) {
    currentLoopMode = CurrentLoopMode.all;
    repeatModeNotifier();
    audioPlayer.setLoopMode(LoopMode.all);
    currentLoopModeIcon = "assets/img/repeat_mode/repeat_all.png";

    // Save loop mode state
    await AppDatabase.instance.savePlayerLoopModeState(
      currentLoopMode: CurrentLoopMode.all,
    );

    // debugPrint("Repeat: All");
    if (context.mounted) {
      showLoopModeSnackBar(
        context,
        AppLocalizations.of(context)!.repeating_all,
      );
    }
  }
}

Future<void> previewMedia(String mediaPath) async {
  await audioPlayerPreview.setSourceDeviceFile(mediaPath);
}

String getCurrentMediaParentFolder(String mediaPath) {
  // Try to correctly interpret the path
  Uri uri = Uri.parse(mediaPath);
  mediaPath = uri.toString();

  // Decode special characters like %20
  String decodedPath = Uri.decodeFull(mediaPath);

  // Remove "file://" if present
  if (decodedPath.startsWith("file:///")) {
    decodedPath = decodedPath.substring(7);
  }

  // Find the last slash and get only the folder path
  int lastSlashIndex = decodedPath.lastIndexOf("/");
  if (lastSlashIndex != -1) {
    return decodedPath.substring(
      0,
      lastSlashIndex,
    ); // Keep everything before the last slash
  }

  return decodedPath; // Return original if no slash is found
}

String getMediaFolderName(String mediaPath) {
  if (mediaPath.isEmpty) return "";

  Uri uri = Uri.parse(mediaPath);
  mediaPath = uri.toString();

  // Decode special characters like %20
  String decodedPath = Uri.decodeFull(mediaPath);

  // Remove prefixes like "file://"
  if (decodedPath.startsWith("file://")) {
    decodedPath = decodedPath.substring(5);
  }

  // Normalize backslashes to forward slashes
  decodedPath = decodedPath.replaceAll("\\", "/");

  // Find the last slash to separate the folder path from the file name
  int lastSlash = decodedPath.lastIndexOf("/");
  if (lastSlash == -1) return ""; // No directory found

  // Get the folder path without the file name
  String folderPath = decodedPath.substring(0, lastSlash);

  // Get the last folder in the path
  int secondSlash = folderPath.lastIndexOf("/");
  if (secondSlash == -1) {
    return folderPath.toUpperCase(); // Only one folder in the path
  }

  // Return the folder name in uppercase
  return folderPath.substring(secondSlash + 1).toUpperCase();
}

// Format media duration. /24h 26h 50h....
String formatDuration(Duration duration) {
  final hours = duration.inHours.toString().padLeft(2, '0');
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

  if (duration.inHours >= 1) {
    return '$hours:$minutes:$seconds';
  } else {
    return '$minutes:$seconds';
  }
}

Future<void> restorePlayerStateFromDatabase({
  required bool preLoadPlayer,
  required double playbackSpeed,
  String? playlistName,
  required List<MediaInfo> currentFolder,
  required int currentMediaIndex,
  required Duration currentDuration,
  required Duration mediaTotalDuration,
  required int dbPlaylistLength,
}) async {
  // loadedFromPlayerState = true;
  playlist.clear();

  playingFromPlaylist = playlistName ?? "";

  String currentFolderPathTemp = '';
  String currentMediaFullPathTemp = '';
  String currentMediaNameTemp = '';

  for (var media in currentFolder.asMap().entries) {
    if (media.key == currentMediaIndex) {
      activeNavigationButton = media.value.mediaRoute!;
      mediaCurrentRouteType = media.value.mediaRoute.toString();

      // Set current folder name
      currentFolderPathTemp = getMediaFolderName(media.value.path);
      currentFolderPath = currentFolderPathTemp;

      // Set current media full path
      currentMediaFullPathTemp = getMediaFullPath(media.value.path);
      currentMediaFullPath = currentMediaFullPathTemp;

      // Set media name
      currentMediaNameTemp = media.value.name;
      currentMediaName = currentMediaNameTemp;

      // Update UI
      currentMediaNameNotifier();
    }

    final mediaItem = MediaItem(
      id: const Uuid().v4(),

      // Using the name of the file as the title by default
      title: media.value.name,
      artUri: Uri.file(notificationPlayerAlbumArt.path),
      extras: {
        'playedFromRoute': media.value.mediaRoute,
        'size': media.value.size,
        'extension': media.value.extension,
        'duration': media.value.duration,
      },
    );

    playlist.add(AudioSource.uri(Uri.file(media.value.path), tag: mediaItem));
    // rebuildPlaybackQueueLengthNotifier();
  }

  // Set playback speed State
  audioPlayer.setSpeed(playbackSpeed);

  // Load sources
  await audioPlayer.setAudioSources(
    playlist,
    initialIndex: currentMediaIndex,
    initialPosition: currentDuration,
    preload: preLoadPlayer,
  );

  if (currentMediaIndex == 0) {
    firstMediaIndex = true;
  }

  /////////////  FORCE SAVE CURRENT STATE ///////////////
  // Because when the audioPlayer set a playlist, it
  // jumps to index 0, then it sets the right index,
  // and it messes with the values already saved in the database
  // So, that's right I need to force resyncing the right values

  await AppDatabase.instance.forceSavePlayerState(
    currentDuration: currentDuration,
    mediaTotalDuration: mediaTotalDuration,
    currentFolder: currentFolder,
    currentMediaIndex: currentMediaIndex,
    playlistName: playlistName,
  );
  /////////////////////////////

  // Update sleekCircularSlider values
  sleekCircularSliderDuration = mediaTotalDuration.inSeconds.toDouble();
  sleekCircularSliderPosition = currentDuration.inSeconds.toDouble();

  if (preLoadPlayer) {
  } else {
    // Update the queue length  based on the database
    playbackQueueLength = dbPlaylistLength;

    // Update the currentIndex based on the database
    currentIndex = currentMediaIndex;

    // Update the current media total duration based on the database
    currentMediaTotalDuration = mediaTotalDuration;

    // Update the media current duration based on the database
    currentMediaDurationPosition = currentDuration;

    // Update screen
    rebuildPlaybackQueueLengthNotifier();
    clearPlaybackQueueStreamController.sink.add(null);

    // Force sync UI fields
    currentFolderPath = currentFolderPathTemp;
    currentMediaName = currentMediaNameTemp;
    currentMediaNameNotifier();
  }
}

Future<void> setFolderAsPlaylist({
  String? playlistName,
  required List<MediaInfo> currentFolder,
  required int currentIndex,
  required BuildContext context,
  required String audioRoute,
}) async {
  if (isRadioOn) {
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
    turnOffRadioStation();
  }
  stopMedia();
  playlist.clear();

  playingFromPlaylist = playlistName ?? "";

  activeNavigationButton = audioRoute.toString(); // Manual attribution
  currentMediaNavigationRouteNotifier();

  // Include the current media route to the MediaInfo obj
  List<MediaInfo> playlistWithMediaRouteIncluded = [];

  for (MediaInfo filePath in currentFolder) {
    late final String routeMediaType;

    if (audioRoute == "NavigationButtons.playlists" ||
        audioRoute == "NavigationButtons.favorites") {
      routeMediaType = audioRoute;
    } else {
      if (filePath.mediaType.toLowerCase() == "video") {
        routeMediaType = "NavigationButtons.video";
      } else {
        routeMediaType = audioRoute;
      }
    }

    // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
    playlistWithMediaRouteIncluded.add(
      filePath.copyWith(mediaRoute: routeMediaType),
    );

    final mediaItem = MediaItem(
      id: const Uuid().v4(),

      // Using the name of the file as the title by default
      title: filePath.name,
      artUri: Uri.file(notificationPlayerAlbumArt.path),
      extras: {
        'playedFromRoute': routeMediaType,
        'size': filePath.size,
        'extension': filePath.extension,
        'duration': filePath.duration,
      },
    );

    playlist.add(AudioSource.uri(Uri.file(filePath.path), tag: mediaItem));
    // Get the current playlist index
    playbackQueueLength = audioPlayer.audioSources.length;
    rebuildPlaybackQueueLengthNotifier();
  }

  audioPlayer.setAudioSources(
    playlist,
    initialIndex: currentIndex,
    initialPosition: Duration.zero,
    preload: true,
  );

  firstMediaIndex = true;

  updateCurrentMediaNameOnlyOnce(context);
  playOrPause(context);

  // Get the current playlist index
  playbackQueueLength = audioPlayer.audioSources.length;
  rebuildPlaybackQueueLengthNotifier();

  rebuildFavoriteScreenNotifier();

  // Save playlist state
  await AppDatabase.instance.savePlayingFromFolderState(
    currentFolder: playlistWithMediaRouteIncluded,
    currentIndex: currentIndex,
    playlistName: playlistName ?? "",
  );
}

Future<void> addFolderToPlaylist({
  required List<MediaInfo> currentFolder,
  required BuildContext context,
  required String audioRoute,
}) async {
  loadedFromPlayerState = false;
  currentMediaNavigationRouteNotifier();

  // Include the current media route to the MediaInfo obj
  List<MediaInfo> playlistWithMediaRouteIncluded = [];

  if (audioPlayer.audioSources.isEmpty) {
    activeNavigationButton = audioRoute.toString(); // Manual attribution
    playlist.clear();

    for (MediaInfo filePath in currentFolder) {
      late final String routeMediaType;

      if (audioRoute == "NavigationButtons.playlists" ||
          audioRoute == "NavigationButtons.favorites") {
        routeMediaType = audioRoute;
      } else {
        if (filePath.mediaType.toLowerCase() == "video") {
          routeMediaType = "NavigationButtons.video";
        } else {
          routeMediaType = audioRoute;
        }
      }

      // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
      playlistWithMediaRouteIncluded.add(
        filePath.copyWith(mediaRoute: routeMediaType),
      );

      final mediaItem = MediaItem(
        id: const Uuid().v4(),

        // Using the name of the file as the title by default
        title: filePath.name,
        artUri: Uri.file(notificationPlayerAlbumArt.path),
        extras: {
          "playedFromRoute": routeMediaType,
          "size": filePath.size,
          "extension": filePath.extension,
          'duration': filePath.duration,
        },
      );

      playlist.add(AudioSource.uri(Uri.file(filePath.path), tag: mediaItem));
      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();
    }

    final shouldPreload = isRadioOn ? false : true;
    audioPlayer.setAudioSources(
      playlist,
      initialIndex: 0,
      initialPosition: Duration.zero,
      preload: shouldPreload,
    );

    // If the radio is turned on
    if (isRadioOn) {
      final firstMedia = currentFolder.first;
      late final String routeMediaType;

      if (audioRoute == "NavigationButtons.playlists" ||
          audioRoute == "NavigationButtons.favorites") {
        routeMediaType = audioRoute;
      } else {
        if (firstMedia.mediaType.toLowerCase() == "video") {
          routeMediaType = "NavigationButtons.video";
        } else {
          routeMediaType = audioRoute;
        }
      }

      // Extract values
      final String mediaRoute = routeMediaType;
      final String mediaName = firstMedia.name;
      final String mediaFolderName = getMediaFolderName(firstMedia.path);
      final String mediaTotalDuration = firstMedia.duration;
      final Duration mediaCurrentDuration = Duration.zero;
      final int firstIndex = 0;
      final int playlistLength = currentFolder.length;

      //
      // Preload values to UI related variables
      activeNavigationButton = mediaRoute;
      mediaCurrentRouteType = mediaRoute;
      mediaCurrentRouteType = audioRoute;
      currentFolderPath = mediaFolderName;
      currentMediaFullPath = getMediaFullPath(firstMedia.path);
      currentMediaName = mediaName;
      playbackQueueLength = playlistLength;
      currentIndex = firstIndex;
      currentMediaTotalDuration = Duration(
        seconds: stringDurationToSeconds(mediaTotalDuration),
      );
      currentMediaDurationPosition = mediaCurrentDuration;

      sleekCircularSliderDuration = currentMediaTotalDuration.inSeconds
          .toDouble();
      sleekCircularSliderPosition = currentMediaDurationPosition.inSeconds
          .toDouble();

      // Update UI
      currentMediaNameNotifier();
      rebuildPlaybackQueueLengthNotifier();
      clearPlaybackQueueStreamController.sink.add(null);

      // Save player state
      await AppDatabase.instance.forceSavePlayerState(
        currentDuration: mediaCurrentDuration,
        mediaTotalDuration: Duration(
          seconds: stringDurationToSeconds(mediaTotalDuration),
        ),
        // Save player playlist state
        currentFolder: playlistWithMediaRouteIncluded,
        currentMediaIndex: firstIndex,
        playlistName: '',
      );
    }

    firstMediaIndex = true;
    if (context.mounted) {
      updateCurrentMediaNameOnlyOnce(context);
    }

    if (!isRadioOn) {
      if (context.mounted) {
        playOrPause(context);
      }
    }

    // Get the current playlist index
    playbackQueueLength = audioPlayer.audioSources.length;
    rebuildPlaybackQueueLengthNotifier();

  } else {
    for (MediaInfo filePath in currentFolder) {
      playlist.clear();

      late final String routeMediaType;

      if (audioRoute == "NavigationButtons.playlists" ||
          audioRoute == "NavigationButtons.favorites") {
        routeMediaType = audioRoute;
      } else {
        if (filePath.mediaType.toLowerCase() == "video") {
          routeMediaType = "NavigationButtons.video";
        } else {
          routeMediaType = audioRoute;
        }
      }

      // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
      playlistWithMediaRouteIncluded.add(
        filePath.copyWith(mediaRoute: routeMediaType),
      );

      final mediaItem = MediaItem(
        id: filePath.name,

        // Using the name of the file as the title by default
        title: filePath.name,
        artUri: Uri.file(notificationPlayerAlbumArt.path),
        extras: {
          "playedFromRoute": routeMediaType,
          "size": filePath.size,
          "extension": filePath.extension,
          'duration': filePath.duration,
        },
      );

      await audioPlayer.addAudioSource(
        AudioSource.uri(Uri.file(filePath.path), tag: mediaItem),
      );
      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();
    }

    // Save player playlist state
    await AppDatabase.instance.saveAddFolderToPlaylistState(
      currentFolder: playlistWithMediaRouteIncluded,
    );
  }
  rebuildFavoriteScreenNotifier();
}

Future<void> addMediaToPlaylist({
  required BuildContext context,
  dynamic mediaPath,
  required String audioRoute,
}) async {
  loadedFromPlayerState = false;

  // Include the current media route to the MediaInfo obj
  List<MediaInfo> playlistWithMediaRouteIncluded = [];

  if (audioPlayer.audioSources.isEmpty) {
    if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      playAfterClosingPlayersPreview = true;
    }
  }

  if (mediaPath is String) {
    currentMediaNavigationRouteNotifier();

    if (audioPlayer.audioSources.isEmpty) {
      activeNavigationButton = audioRoute.toString(); // Manual attribution
      audioPlayerWasPlaying = true;
      playlist.clear();

      // Gets the path of the matched file and
      // and return it as a MediaModel from the Database
      List<MediaInfo> mediaModel = await AppDatabase.instance
          .returnMediaPathAsModel(mediaPath);

      late final String routeMediaType;

      if (audioRoute == "NavigationButtons.playlists" ||
          audioRoute == "NavigationButtons.favorites") {
        routeMediaType = audioRoute;
      } else {
        if (mediaModel.first.mediaType.toLowerCase() == "video") {
          routeMediaType = "NavigationButtons.video";
        } else {
          routeMediaType = audioRoute;
        }
      }

      // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
      playlistWithMediaRouteIncluded.add(
        mediaModel.first.copyWith(mediaRoute: routeMediaType),
      );

      final mediaItem = MediaItem(
        id: const Uuid().v4(),

        // Using the name of the file as the title by default
        title: mediaModel.first.name,
        artUri: Uri.file(notificationPlayerAlbumArt.path),
        extras: {
          "playedFromRoute": routeMediaType,
          "size": mediaModel.first.size,
          "extension": mediaModel.first.extension,
          'duration': mediaModel.first.duration,
        },
      );

      playlist.add(AudioSource.uri(Uri.file(mediaPath), tag: mediaItem));

      final shouldPreload = isRadioOn ? false : true;
      audioPlayer.setAudioSources(
        playlist,
        initialIndex: 0,
        preload: shouldPreload,
      );

      // If the radio is turned on
      if (isRadioOn) {
        final firstMedia = mediaModel.first;

        // Extract values
        final String mediaRoute = routeMediaType;
        final String mediaName = firstMedia.name;
        final String mediaFolderName = getMediaFolderName(firstMedia.path);
        final String mediaTotalDuration = firstMedia.duration;
        final Duration mediaCurrentDuration = Duration.zero;
        final int firstIndex = 0;
        final int playlistLength = 1;

        //
        // Preload values to UI related variables
        activeNavigationButton = mediaRoute;
        mediaCurrentRouteType = mediaRoute;
        mediaCurrentRouteType = audioRoute;
        currentFolderPath = mediaFolderName;
        currentMediaFullPath = getMediaFullPath(firstMedia.path);
        currentMediaName = mediaName;
        playbackQueueLength = playlistLength;
        currentIndex = firstIndex;
        currentMediaTotalDuration = Duration(
          seconds: stringDurationToSeconds(mediaTotalDuration),
        );
        currentMediaDurationPosition = mediaCurrentDuration;

        sleekCircularSliderDuration = currentMediaTotalDuration.inSeconds
            .toDouble();
        sleekCircularSliderPosition = currentMediaDurationPosition.inSeconds
            .toDouble();

        // Update UI
        currentMediaNameNotifier();
        rebuildPlaybackQueueLengthNotifier();
        clearPlaybackQueueStreamController.sink.add(null);

        // Save player state
        await AppDatabase.instance.forceSavePlayerState(
          currentDuration: mediaCurrentDuration,
          mediaTotalDuration: Duration(
            seconds: stringDurationToSeconds(mediaTotalDuration),
          ),
          // Save player playlist state
          currentFolder: playlistWithMediaRouteIncluded,
          currentMediaIndex: firstIndex,
          playlistName: '',
        );
      }

      firstMediaIndex = true;
      if (context.mounted) {
        updateCurrentMediaNameOnlyOnce(context);
      }
      if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      } else {
        if (context.mounted) {
          if (!isRadioOn) {
            // playOrPause(context);
          }
        }
      }
      if (context.mounted) {
        showAddedToPlaylistSnackBar(
          context,
          "",
          mediaName(mediaPath),
          AppLocalizations.of(context)!.added_to_queue,
        );
      }

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      // // Save playlist State
      await AppDatabase.instance.saveAddMediaToPlaylistState(
        media: playlistWithMediaRouteIncluded.first,
      );
    } else {
      playlist.clear();

      // Gets the path of the matched file and
      // and return it as a MediaModel from the Database
      List<MediaInfo> mediaModel = await AppDatabase.instance
          .returnMediaPathAsModel(mediaPath);

      late final String routeMediaType;

      if (audioRoute == "NavigationButtons.playlists" ||
          audioRoute == "NavigationButtons.favorites") {
        routeMediaType = audioRoute;
      } else {
        if (mediaModel.first.mediaType.toLowerCase() == "video") {
          routeMediaType = "NavigationButtons.video";
        } else {
          routeMediaType = audioRoute;
        }
      }

      // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
      playlistWithMediaRouteIncluded.add(
        mediaModel.first.copyWith(mediaRoute: routeMediaType),
      );

      final mediaItem = MediaItem(
        id: const Uuid().v4(),
        // Using the name of the file as the title by default
        title: mediaModel.first.name,
        artUri: Uri.file(notificationPlayerAlbumArt.path),
        extras: {
          "playedFromRoute": routeMediaType,
          "size": mediaModel.first.size,
          "extension": mediaModel.first.extension,
          'duration': mediaModel.first.duration,
        },
      );

      await audioPlayer.addAudioSource(
        AudioSource.uri(Uri.file(mediaPath), tag: mediaItem),
      );

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      if (context.mounted) {
        showAddedToPlaylistSnackBar(
          context,
          "",
          mediaName(mediaPath),
          AppLocalizations.of(context)!.added_to_queue,
        );
      }

      // Save playlist State
      await AppDatabase.instance.saveAddMediaToPlaylistState(
        media: playlistWithMediaRouteIncluded.first,
      );
    }
    rebuildFavoriteScreenNotifier();
  } else if (mediaPath is Set<MediaInfo>) {
    currentMediaNavigationRouteNotifier();

    activeNavigationButton = audioRoute.toString(); // Manual attribution
    audioPlayerWasPlaying = true;
    playlist.clear();

    if (audioPlayer.audioSources.isEmpty) {
      playlist.clear();
      for (MediaInfo media in mediaPath) {
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (media.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
        playlistWithMediaRouteIncluded.add(
          media.copyWith(mediaRoute: routeMediaType),
        );

        final mediaItem = MediaItem(
          id: const Uuid().v4(),

          // Using the name of the file as the title by default
          title: media.name,
          artUri: Uri.file(notificationPlayerAlbumArt.path),
          extras: {
            "playedFromRoute": routeMediaType,
            "size": media.size,
            "extension": media.extension,
            'duration': media.duration,
          },
        );

        playlist.add(AudioSource.uri(Uri.file(media.path), tag: mediaItem));

        // Get the current playlist index
        playbackQueueLength = audioPlayer.audioSources.length;
        rebuildPlaybackQueueLengthNotifier();
      }

      final shouldPreload = isRadioOn ? false : true;
      audioPlayer.setAudioSources(
        playlist,
        initialIndex: 0,
        preload: shouldPreload,
      );

      // If the radio is turned on
      if (isRadioOn) {
        final firstMedia = mediaPath.first;
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (firstMedia.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Extract values
        final String mediaRoute = routeMediaType;
        final String mediaName = firstMedia.name;
        final String mediaFolderName = getMediaFolderName(firstMedia.path);
        final String mediaTotalDuration = firstMedia.duration;
        final Duration mediaCurrentDuration = Duration.zero;
        final int firstIndex = 0;
        final int playlistLength = mediaPath.length;

        //
        // Preload values to UI related variables
        activeNavigationButton = mediaRoute;
        mediaCurrentRouteType = mediaRoute;
        mediaCurrentRouteType = audioRoute;
        currentFolderPath = mediaFolderName;
        currentMediaFullPath = getMediaFullPath(firstMedia.path);
        currentMediaName = mediaName;
        playbackQueueLength = playlistLength;
        currentIndex = firstIndex;
        currentMediaTotalDuration = Duration(
          seconds: stringDurationToSeconds(mediaTotalDuration),
        );
        currentMediaDurationPosition = mediaCurrentDuration;

        sleekCircularSliderDuration = currentMediaTotalDuration.inSeconds
            .toDouble();
        sleekCircularSliderPosition = currentMediaDurationPosition.inSeconds
            .toDouble();

        // Update UI
        currentMediaNameNotifier();
        rebuildPlaybackQueueLengthNotifier();
        clearPlaybackQueueStreamController.sink.add(null);

        // Save player state
        await AppDatabase.instance.forceSavePlayerState(
          currentDuration: mediaCurrentDuration,
          mediaTotalDuration: Duration(
            seconds: stringDurationToSeconds(mediaTotalDuration),
          ),
          // Save player playlist state
          currentFolder: playlistWithMediaRouteIncluded,
          currentMediaIndex: firstIndex,
          playlistName: '',
        );
      }

      firstMediaIndex = true;
      if (context.mounted) {
        updateCurrentMediaNameOnlyOnce(context);
      }

      if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      } else {
        if (!isRadioOn) {
          if (context.mounted) {
            playOrPause(context);
          }
        }
      }
      if (context.mounted) {
        showAddedToPlaylistSnackBar(
          context,
          "",
          AppLocalizations.of(context)!.song_plural(mediaPath.length),
          AppLocalizations.of(context)!.added_to_queue_plural(mediaPath.length),
        );
      }

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      // Save playlist State
      await AppDatabase.instance.saveAddMediaToPlaylistState(
        media: playlistWithMediaRouteIncluded,
      );
    } else {
      playlist.clear();

      for (MediaInfo media in mediaPath) {
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (media.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
        playlistWithMediaRouteIncluded.add(
          media.copyWith(mediaRoute: routeMediaType),
        );

        final mediaItem = MediaItem(
          id: const Uuid().v4(),

          // Using the name of the file as the title by default
          title: media.name,
          artUri: Uri.file(notificationPlayerAlbumArt.path),
          extras: {
            "playedFromRoute": routeMediaType,
            "size": media.size,
            "extension": media.extension,
            'duration': media.duration,
          },
        );

        await audioPlayer.addAudioSource(
          AudioSource.uri(Uri.file(media.path), tag: mediaItem),
        );

        // Get the current playlist index
        playbackQueueLength = audioPlayer.audioSources.length;
        rebuildPlaybackQueueLengthNotifier();
      }

      if (context.mounted) {
        showAddedToPlaylistSnackBar(
          context,
          "",
          AppLocalizations.of(context)!.song_plural(mediaPath.length),
          AppLocalizations.of(context)!.added_to_queue_plural(mediaPath.length),
        );
      }

      // Save playlist State
      await AppDatabase.instance.saveAddMediaToPlaylistState(
        media: playlistWithMediaRouteIncluded,
      );
    }
    rebuildFavoriteScreenNotifier();
  } else if (mediaPath is List<MediaInfo>) {
    currentMediaNavigationRouteNotifier();

    activeNavigationButton = audioRoute.toString(); // Manual attribution
    audioPlayerWasPlaying = true;
    playlist.clear();

    if (audioPlayer.audioSources.isEmpty) {
      playlist.clear();
      for (MediaInfo media in mediaPath) {
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (media.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
        playlistWithMediaRouteIncluded.add(
          media.copyWith(mediaRoute: routeMediaType),
        );

        final mediaItem = MediaItem(
          id: const Uuid().v4(),

          // Using the name of the file as the title by default
          title: media.name,
          artUri: Uri.file(notificationPlayerAlbumArt.path),
          extras: {
            "playedFromRoute": routeMediaType,
            "size": media.size,
            "extension": media.extension,
            'duration': media.duration,
          },
        );

        playlist.add(AudioSource.uri(Uri.file(media.path), tag: mediaItem));

        // Get the current playlist index
        playbackQueueLength = audioPlayer.audioSources.length;
        rebuildPlaybackQueueLengthNotifier();
      }

      final shouldPreload = isRadioOn ? false : true;
      audioPlayer.setAudioSources(
        playlist,
        initialIndex: 0,
        preload: shouldPreload,
      );

      // If the radio is turned on
      if (isRadioOn) {
        final firstMedia = mediaPath.first;
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (firstMedia.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Extract values
        final String mediaRoute = routeMediaType;
        final String mediaName = firstMedia.name;
        final String mediaFolderName = getMediaFolderName(firstMedia.path);
        final String mediaTotalDuration = firstMedia.duration;
        final Duration mediaCurrentDuration = Duration.zero;
        final int firstIndex = 0;
        final int playlistLength = mediaPath.length;

        //
        // Preload values to UI related variables
        activeNavigationButton = mediaRoute;
        mediaCurrentRouteType = mediaRoute;
        mediaCurrentRouteType = audioRoute;
        currentFolderPath = mediaFolderName;
        currentMediaFullPath = getMediaFullPath(firstMedia.path);
        currentMediaName = mediaName;
        playbackQueueLength = playlistLength;
        currentIndex = firstIndex;
        currentMediaTotalDuration = Duration(
          seconds: stringDurationToSeconds(mediaTotalDuration),
        );
        currentMediaDurationPosition = mediaCurrentDuration;

        sleekCircularSliderDuration = currentMediaTotalDuration.inSeconds
            .toDouble();
        sleekCircularSliderPosition = currentMediaDurationPosition.inSeconds
            .toDouble();

        // Update UI
        currentMediaNameNotifier();
        rebuildPlaybackQueueLengthNotifier();
        clearPlaybackQueueStreamController.sink.add(null);

        // Save player state
        await AppDatabase.instance.forceSavePlayerState(
          currentDuration: mediaCurrentDuration,
          mediaTotalDuration: Duration(
            seconds: stringDurationToSeconds(mediaTotalDuration),
          ),
          // Save player playlist state
          currentFolder: playlistWithMediaRouteIncluded,
          currentMediaIndex: firstIndex,
          playlistName: '',
        );
      }

      firstMediaIndex = true;
      if (context.mounted) {
        updateCurrentMediaNameOnlyOnce(context);
      }

      if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      } else {
        if (!isRadioOn) {
          if (context.mounted) {
            playOrPause(context);
          }
        }
      }
      if (context.mounted) {
        showAddedToPlaylistSnackBar(
          context,
          "",
          AppLocalizations.of(context)!.song_plural(mediaPath.length),
          AppLocalizations.of(context)!.added_to_queue_plural(mediaPath.length),
        );
      }

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      // Save playlist State
      await AppDatabase.instance.saveAddMediaToPlaylistState(
        media: playlistWithMediaRouteIncluded,
      );
    } else {
      playlist.clear();

      for (MediaInfo media in mediaPath) {
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (media.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
        playlistWithMediaRouteIncluded.add(
          media.copyWith(mediaRoute: routeMediaType),
        );

        final mediaItem = MediaItem(
          id: const Uuid().v4(),

          // Using the name of the file as the title by default
          title: media.name,
          artUri: Uri.file(notificationPlayerAlbumArt.path),
          extras: {
            "playedFromRoute": routeMediaType,
            "size": media.size,
            "extension": media.extension,
            'duration': media.duration,
          },
        );

        await audioPlayer.addAudioSource(
          AudioSource.uri(Uri.file(media.path), tag: mediaItem),
        );

        // Get the current playlist index
        playbackQueueLength = audioPlayer.audioSources.length;
        rebuildPlaybackQueueLengthNotifier();
      }

      if (context.mounted) {
        showAddedToPlaylistSnackBar(
          context,
          "",
          AppLocalizations.of(context)!.song_plural(mediaPath.length),
          AppLocalizations.of(context)!.added_to_queue_plural(mediaPath.length),
        );
      }

      // Save playlist State
      await AppDatabase.instance.saveAddMediaToPlaylistState(
        media: playlistWithMediaRouteIncluded,
      );
    }
    rebuildFavoriteScreenNotifier();
  }
}

Future<void> addToPlayNext({
  required dynamic playNextFilePath,
  required BuildContext context,
  required String audioRoute,
}) async {
  loadedFromPlayerState = false;
  if (audioPlayer.audioSources.isEmpty) {
    if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      playAfterClosingPlayersPreview = true;
    }
  }

  // Include the current media route to the MediaInfo obj
  List<MediaInfo> playlistWithMediaRouteIncluded = [];

  if (playNextFilePath is String) {
    if (audioPlayer.audioSources.isEmpty) {
      activeNavigationButton = audioRoute.toString(); // Manual attribution
    }

    currentMediaNavigationRouteNotifier();

    // Gets the path of the matched file and
    // and return it as a MediaModel from the Database
    List<MediaInfo> mediaModel = await AppDatabase.instance
        .returnMediaPathAsModel(playNextFilePath);

    late final String routeMediaType;

    if (audioRoute == "NavigationButtons.playlists" ||
        audioRoute == "NavigationButtons.favorites") {
      routeMediaType = audioRoute;
    } else {
      if (mediaModel.first.mediaType.toLowerCase() == "video") {
        routeMediaType = "NavigationButtons.video";
      } else {
        routeMediaType = audioRoute;
      }
    }

    // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
    playlistWithMediaRouteIncluded.add(
      mediaModel.first.copyWith(mediaRoute: routeMediaType),
    );

    final mediaItem = MediaItem(
      id: mediaModel.first.name,

      // Using the name of the file as the title by default
      title: mediaModel.first.name,
      // artist: metadata?.albumArtistName ?? AppLocalizations.of(context)!.unknown_artist,
      artUri: Uri.file(notificationPlayerAlbumArt.path),
      extras: {
        "playedFromRoute": routeMediaType,
        "size": mediaModel.first.size,
        "extension": mediaModel.first.extension,
        'duration': mediaModel.first.duration,
      },
    );

    if (audioPlayer.audioSources.isEmpty) {
      audioPlayerWasPlaying = true;
      playlist.clear();
      playlist.add(AudioSource.uri(Uri.file(playNextFilePath), tag: mediaItem));

      final shouldPreload = isRadioOn ? false : true;
      audioPlayer.setAudioSources(
        playlist,
        initialIndex: 0,
        preload: shouldPreload,
      );

      // If the radio is turned on
      if (isRadioOn) {
        final firstMedia = mediaModel.first;

        // Extract values
        final String mediaRoute = routeMediaType;
        final String mediaName = firstMedia.name;
        final String mediaFolderName = getMediaFolderName(firstMedia.path);
        final String mediaTotalDuration = firstMedia.duration;
        final Duration mediaCurrentDuration = Duration.zero;
        final int firstIndex = 0;
        final int playlistLength = 1;

        //
        // Preload values to UI related variables
        activeNavigationButton = mediaRoute;
        mediaCurrentRouteType = mediaRoute;
        mediaCurrentRouteType = audioRoute;
        currentFolderPath = mediaFolderName;
        currentMediaFullPath = getMediaFullPath(firstMedia.path);
        currentMediaName = mediaName;
        playbackQueueLength = playlistLength;
        currentIndex = firstIndex;
        currentMediaTotalDuration = Duration(
          seconds: stringDurationToSeconds(mediaTotalDuration),
        );
        currentMediaDurationPosition = mediaCurrentDuration;

        sleekCircularSliderDuration = currentMediaTotalDuration.inSeconds
            .toDouble();
        sleekCircularSliderPosition = currentMediaDurationPosition.inSeconds
            .toDouble();

        // Update UI
        currentMediaNameNotifier();
        rebuildPlaybackQueueLengthNotifier();
        clearPlaybackQueueStreamController.sink.add(null);

        // Save player state
        await AppDatabase.instance.forceSavePlayerState(
          currentDuration: mediaCurrentDuration,
          mediaTotalDuration: Duration(
            seconds: stringDurationToSeconds(mediaTotalDuration),
          ),
          // Save player playlist state
          currentFolder: playlistWithMediaRouteIncluded,
          currentMediaIndex: firstIndex,
          playlistName: '',
        );
      }

      firstMediaIndex = true;
      if (context.mounted) {
        updateCurrentMediaNameOnlyOnce(context);
      }

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      } else {
        if (context.mounted) {
          if (!isRadioOn) {
            playOrPause(context);
          }
        }
      }

      // Save playlist state
      await AppDatabase.instance.saveAddToPlayNextState(
        index: 0,
        media: playlistWithMediaRouteIncluded.first,
      );
    } else {
      playlist.clear();
      // audioSources.insert(
      audioPlayer.insertAudioSource(
        currentIndex.toInt() + 1,
        AudioSource.uri(Uri.file(playNextFilePath), tag: mediaItem),
      );

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      // Save playlist state
      await AppDatabase.instance.saveAddToPlayNextState(
        index: currentIndex.toInt() + 1,
        media: playlistWithMediaRouteIncluded.first,
      );
    }
    rebuildFavoriteScreenNotifier();
  } else if (playNextFilePath is Set<MediaInfo>) {
    if (audioPlayer.audioSources.isEmpty) {
      activeNavigationButton = audioRoute.toString(); // Manual attribution
    }
    currentMediaNavigationRouteNotifier();

    List<AudioSource> selectedMedia = [];

    for (MediaInfo media in playNextFilePath) {
      late final String routeMediaType;

      if (audioRoute == "NavigationButtons.playlists" ||
          audioRoute == "NavigationButtons.favorites") {
        routeMediaType = audioRoute;
      } else {
        if (media.mediaType.toLowerCase() == "video") {
          routeMediaType = "NavigationButtons.video";
        } else {
          routeMediaType = audioRoute;
        }
      }

      // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
      playlistWithMediaRouteIncluded.add(
        media.copyWith(mediaRoute: routeMediaType),
      );

      final mediaItem = MediaItem(
        id: media.name,
        title: media.name,
        artUri: Uri.file(notificationPlayerAlbumArt.path),
        extras: {
          "playedFromRoute": routeMediaType,
          "size": media.size,
          "extension": media.extension,
          'duration': media.duration,
        },
      );

      selectedMedia.add(AudioSource.uri(Uri.file(media.path), tag: mediaItem));
    }

    if (audioPlayer.audioSources.isEmpty) {
      audioPlayerWasPlaying = true;
      playlist.clear();
      playlist.addAll(selectedMedia);

      final shouldPreload = isRadioOn ? false : true;
      audioPlayer.setAudioSources(
        playlist,
        initialIndex: 0,
        preload: shouldPreload,
      );

      // If the radio is turned on
      if (isRadioOn) {
        final firstMedia = playNextFilePath.first;
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (firstMedia.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Extract values
        final String mediaRoute = routeMediaType;
        final String mediaName = firstMedia.name;
        final String mediaFolderName = getMediaFolderName(firstMedia.path);
        final String mediaTotalDuration = firstMedia.duration;
        final Duration mediaCurrentDuration = Duration.zero;
        final int firstIndex = 0;
        final int playlistLength = playNextFilePath.length;

        //
        // Preload values to UI related variables
        activeNavigationButton = mediaRoute;
        mediaCurrentRouteType = mediaRoute;
        mediaCurrentRouteType = audioRoute;
        currentFolderPath = mediaFolderName;
        currentMediaFullPath = getMediaFullPath(firstMedia.path);
        currentMediaName = mediaName;
        playbackQueueLength = playlistLength;
        currentIndex = firstIndex;
        currentMediaTotalDuration = Duration(
          seconds: stringDurationToSeconds(mediaTotalDuration),
        );
        currentMediaDurationPosition = mediaCurrentDuration;

        sleekCircularSliderDuration = currentMediaTotalDuration.inSeconds
            .toDouble();
        sleekCircularSliderPosition = currentMediaDurationPosition.inSeconds
            .toDouble();

        // Update UI
        currentMediaNameNotifier();
        rebuildPlaybackQueueLengthNotifier();
        clearPlaybackQueueStreamController.sink.add(null);

        // Save player state
        await AppDatabase.instance.forceSavePlayerState(
          currentDuration: mediaCurrentDuration,
          mediaTotalDuration: Duration(
            seconds: stringDurationToSeconds(mediaTotalDuration),
          ),
          // Save player playlist state
          currentFolder: playlistWithMediaRouteIncluded,
          currentMediaIndex: firstIndex,
          playlistName: '',
        );
      }

      firstMediaIndex = true;
      if (context.mounted) {
        updateCurrentMediaNameOnlyOnce(context);
      }

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      } else {
        if (!isRadioOn) {
          if (context.mounted) {
            playOrPause(context);
          }
        }
      }

      // Save playlist state
      await AppDatabase.instance.saveAddToPlayNextState(
        index: 0,
        media: playlistWithMediaRouteIncluded,
      );
    } else {
      playlist.clear();
      // audioSources.insert(
      audioPlayer.insertAudioSources(currentIndex.toInt() + 1, selectedMedia);

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      // Save playlist state
      await AppDatabase.instance.saveAddToPlayNextState(
        index: currentIndex.toInt() + 1,
        media: playlistWithMediaRouteIncluded,
      );
    }
    rebuildFavoriteScreenNotifier();
  } else if (playNextFilePath is List<MediaInfo>) {
    if (audioPlayer.audioSources.isEmpty) {
      activeNavigationButton = audioRoute.toString(); // Manual attribution
    }
    currentMediaNavigationRouteNotifier();

    List<AudioSource> selectedMedia = [];

    for (MediaInfo media in playNextFilePath) {
      late final String routeMediaType;

      if (audioRoute == "NavigationButtons.playlists" ||
          audioRoute == "NavigationButtons.favorites") {
        routeMediaType = audioRoute;
      } else {
        if (media.mediaType.toLowerCase() == "video") {
          routeMediaType = "NavigationButtons.video";
        } else {
          routeMediaType = audioRoute;
        }
      }

      // Get the current routeMediaType and add to the playlistWithMediaRouteIncluded
      playlistWithMediaRouteIncluded.add(
        media.copyWith(mediaRoute: routeMediaType),
      );

      final mediaItem = MediaItem(
        id: media.name,
        title: media.name,
        artUri: Uri.file(notificationPlayerAlbumArt.path),
        extras: {
          "playedFromRoute": routeMediaType,
          "size": media.size,
          "extension": media.extension,
          'duration': media.duration,
        },
      );

      selectedMedia.add(AudioSource.uri(Uri.file(media.path), tag: mediaItem));
    }

    if (audioPlayer.audioSources.isEmpty) {
      audioPlayerWasPlaying = true;
      playlist.clear();
      playlist.addAll(selectedMedia);

      final shouldPreload = isRadioOn ? false : true;
      audioPlayer.setAudioSources(
        playlist,
        initialIndex: 0,
        preload: shouldPreload,
      );

      // If the radio is turned on
      if (isRadioOn) {
        final firstMedia = playNextFilePath.first;
        late final String routeMediaType;

        if (audioRoute == "NavigationButtons.playlists" ||
            audioRoute == "NavigationButtons.favorites") {
          routeMediaType = audioRoute;
        } else {
          if (firstMedia.mediaType.toLowerCase() == "video") {
            routeMediaType = "NavigationButtons.video";
          } else {
            routeMediaType = audioRoute;
          }
        }

        // Extract values
        final String mediaRoute = routeMediaType;
        final String mediaName = firstMedia.name;
        final String mediaFolderName = getMediaFolderName(firstMedia.path);
        final String mediaTotalDuration = firstMedia.duration;
        final Duration mediaCurrentDuration = Duration.zero;
        final int firstIndex = 0;
        final int playlistLength = playNextFilePath.length;

        //
        // Preload values to UI related variables
        activeNavigationButton = mediaRoute;
        mediaCurrentRouteType = mediaRoute;
        mediaCurrentRouteType = audioRoute;
        currentFolderPath = mediaFolderName;
        currentMediaFullPath = getMediaFullPath(firstMedia.path);
        currentMediaName = mediaName;
        playbackQueueLength = playlistLength;
        currentIndex = firstIndex;
        currentMediaTotalDuration = Duration(
          seconds: stringDurationToSeconds(mediaTotalDuration),
        );
        currentMediaDurationPosition = mediaCurrentDuration;

        sleekCircularSliderDuration = currentMediaTotalDuration.inSeconds
            .toDouble();
        sleekCircularSliderPosition = currentMediaDurationPosition.inSeconds
            .toDouble();

        // Update UI
        currentMediaNameNotifier();
        rebuildPlaybackQueueLengthNotifier();
        clearPlaybackQueueStreamController.sink.add(null);

        // Save player state
        await AppDatabase.instance.forceSavePlayerState(
          currentDuration: mediaCurrentDuration,
          mediaTotalDuration: Duration(
            seconds: stringDurationToSeconds(mediaTotalDuration),
          ),
          // Save player playlist state
          currentFolder: playlistWithMediaRouteIncluded,
          currentMediaIndex: firstIndex,
          playlistName: '',
        );
      }

      firstMediaIndex = true;
      if (context.mounted) {
        updateCurrentMediaNameOnlyOnce(context);
      }

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      if (isMediaPreviewBottomSheetOpen || isMultiSelectionScreenOpen) {
      } else {
        if (!isRadioOn) {
          if (context.mounted) {
            playOrPause(context);
          }
        }
      }

      // Save playlist state
      await AppDatabase.instance.saveAddToPlayNextState(
        index: 0,
        media: playlistWithMediaRouteIncluded,
      );
    } else {
      playlist.clear();
      // audioSources.insert(
      audioPlayer.insertAudioSources(currentIndex.toInt() + 1, selectedMedia);

      // Get the current playlist index
      playbackQueueLength = audioPlayer.audioSources.length;
      rebuildPlaybackQueueLengthNotifier();

      // Save playlist state
      await AppDatabase.instance.saveAddToPlayNextState(
        index: currentIndex.toInt() + 1,
        media: playlistWithMediaRouteIncluded,
      );
    }
    rebuildFavoriteScreenNotifier();
  }
}

Future<bool> playlistNameAlreadyExist(String text) async {
  String trimmedText = text.trim().toLowerCase();
  if (trimmedText.isEmpty) return false;

  final List<Playlists> playlist = await AppDatabase.instance.getAllPlaylists();

  for (var playlistName in playlist) {
    if (playlistName.playlistName.toLowerCase() == trimmedText) {
      return true;
    }
  }
  return false;
}

bool isVicyosRadioRecordingsFolder(String folder) {
  return folder.contains('/storage/emulated/0/Music/Vicyos Radio Recordings');
}

bool currentMediaHasSameFolderPath({required String folderPath}) {
  return folderPath.toLowerCase() ==
      getMediaFolderWithLastSlash(currentMediaFullPath.toLowerCase());
}

void updateMediaNameAndFolderNameManually() {
  // Get the current playing queue
  final playlist = audioPlayer.sequence;

  // If it's empty, skip the rest of the code
  if (playlist.isEmpty) return;

  // Get the current index
  final source = playlist[audioPlayer.currentIndex!];

  // Get the media and folder name and update the current folder and media name
  if (source is ProgressiveAudioSource) {
    String sourceFullPath = getMediaFullPath(source.uri.toFilePath());
    currentMediaName = mediaName(sourceFullPath);
    currentFolderPath = getMediaFolderName(sourceFullPath);
    currentMediaNameNotifier();
  }
}

String getMediaFolderWithLastSlash(String mediaPath) {
  if (mediaPath.isEmpty) return "";

  Uri uri = Uri.parse(mediaPath);
  mediaPath = uri.toString();

  // Decode special characters like %20
  String decodedPath = Uri.decodeFull(mediaPath);

  // Remove prefixes like "file://"
  if (decodedPath.startsWith("file://")) {
    decodedPath = decodedPath.substring(7);
  }

  // Normalize backslashes to forward slashes
  decodedPath = decodedPath.replaceAll("\\", "/");

  // Find the last slash
  int lastSlash = decodedPath.lastIndexOf("/");
  if (lastSlash == -1) return "";

  // Returns the folder path WITH the slash at the end
  return decodedPath.substring(0, lastSlash + 1);
}

String formatMediaDuration(int? durationMs) {
  if (durationMs == null || durationMs <= 0) return "";

  final totalSeconds = durationMs ~/ 1000;

  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    return "${hours.toString().padLeft(2, '0')}:"
        "${minutes.toString().padLeft(2, '0')}:"
        "${seconds.toString().padLeft(2, '0')}";
  } else {
    return "${minutes.toString().padLeft(2, '0')}:"
        "${seconds.toString().padLeft(2, '0')}";
  }
}

int stringDurationToSeconds(String time) {
  final parts = time.split(':').map(int.parse).toList();

  if (parts.length == 2) {
    return (parts[0] * 60) + parts[1];
  } else if (parts.length == 3) {
    return (parts[0] * 3600) + (parts[1] * 60) + parts[2];
  } else {
    throw FormatException('Invalid duration format');
  }
}

Future<void> restoreMediaPlayerLoopMode({required String loopMode}) async {
  switch (loopMode) {
    case 'CurrentLoopMode.off':
      currentLoopMode = CurrentLoopMode.off;
      audioPlayer.setLoopMode(LoopMode.off);
      audioPlayer.setShuffleModeEnabled(false);
      currentLoopModeIcon = "assets/img/repeat_mode/repeat_none.png";
      repeatModeNotifier();
      break;

    case 'CurrentLoopMode.shuffle':
      currentLoopMode = CurrentLoopMode.shuffle;
      audioPlayer.setLoopMode(LoopMode.all);
      audioPlayer.setShuffleModeEnabled(true);
      currentLoopModeIcon = "assets/img/repeat_mode/shuffle_1.png";
      repeatModeNotifier();
      break;

    case 'CurrentLoopMode.one':
      currentLoopMode = CurrentLoopMode.one;
      audioPlayer.setLoopMode(LoopMode.one);
      audioPlayer.setShuffleModeEnabled(false);
      currentLoopModeIcon = "assets/img/repeat_mode/repeat_one.png";
      repeatModeNotifier();
      break;

    case 'CurrentLoopMode.all':
      currentLoopMode = CurrentLoopMode.all;
      audioPlayer.setLoopMode(LoopMode.all);
      audioPlayer.setShuffleModeEnabled(false);
      currentLoopModeIcon = "assets/img/repeat_mode/repeat_all.png";
      repeatModeNotifier();
      break;

    default:
      currentLoopMode = CurrentLoopMode.all;
      audioPlayer.setLoopMode(LoopMode.all);
      audioPlayer.setShuffleModeEnabled(false);
      currentLoopModeIcon = "assets/img/repeat_mode/repeat_all.png";
      repeatModeNotifier();
  }
}

String capitalizeFirst(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}
