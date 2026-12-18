// This function should be used on a flutter.initState or GetX.on_init_app();

import 'package:audio_service/audio_service.dart';
import 'package:audioplayers/audioplayers.dart' as audio_players;
import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

double safe(double v) {
  if (v.isNaN || v.isInfinite) return 0;
  return v;
}

void audioPlayerStreamListeners() {
  // Getting the current media path and its folder
  // Using Dart distinct()
  audioPlayer.sequenceStateStream
      .map((sequenceState) => sequenceState.currentSource)
      .where((src) {
        return src is UriAudioSource;
      })
      .map((src) {
        return src as UriAudioSource;
      })
      .distinct()
      .listen((gettingCurrentSource) {
        final currentSource = gettingCurrentSource;

        currentFolderPath = getMediaFolderName(currentSource.uri.toString());
        currentMediaFullPath = getMediaFullPath(currentSource.uri.toString());

        isMediaFavoriteToggleNotifier();
      });

  audioPlayer.positionStream.listen((position) {
    double pos = position.inSeconds.toDouble();

    // Avoids invalid values
    pos = safe(pos);
    // If the position is greater then the current duration, make it zero
    if (pos > sleekCircularSliderDuration) pos = 0;

    sleekCircularSliderPosition = pos;
    currentMediaDurationPosition = Duration(seconds: pos.toInt());
    currentMediaDurationPositionNotifier();
  });

  // Get the duration and the full duration of the media for the sleekCircularSlider
  audioPlayer.durationStream.listen((duration) {
    double dur = duration?.inSeconds.toDouble() ?? 0;

    // Avoids NaN
    dur = (dur <= 0) ? 0 /*1*/ : dur; // Never let it be a zero

    sleekCircularSliderDuration = safe(dur);
    currentMediaTotalDuration = Duration(seconds: safe(dur).toInt());

    currentMediaTotalDurationNotifier();

    // If the media is changed, reset the position
    sleekCircularSliderPosition = 0;

    // todo: test it in the future:
    // If the media is changed, reset the position
    // currentMediaDurationPosition = Duration(seconds: 0);
    // currentMediaDurationPositionNotifier();
  });

  audioPlayer.playerStateStream.listen(
    (playerState) async {
      // If the player state is idle, stop playback, clean the playlist and update the UI
      if (playerState.processingState == ProcessingState.idle) {
        // clearPlaylist();
      }

      // Pause PlayerPreview if the main audioPlayer is playing
      // to avoid simultaneous audio playback
      if (audioPlayerPreview.state.toString() == "PlayerState.playing" &&
          playerState.playing == true) {
        audioPlayerPreview.pause();
      }

      // Pause flutterSoundPlayer when main player starts playing
      if (flutterSoundPlayer.isPlaying && playerState.playing == true) {
        flutterSoundPlayer.pausePlayer();
      }

      if (playerState.processingState == ProcessingState.completed) {
        mediaIsPlaying = false;
      }

      if (playerState.processingState == ProcessingState.completed &&
          audioPlayer.loopMode == LoopMode.off) {
        audioPlayer.setAudioSources(
            preload: true,
            audioPlayer.audioSources,
            initialIndex: audioPlayer.currentIndex);
        audioPlayer.pause();
      }

      // Update the pause button if the player is interrupted
      if (playerState.playing == false &&
          playerState.processingState == ProcessingState.ready) {
        mediaIsPlaying = false;

        // Update the media current duration state when the player is paused
        await AppDatabase.instance.saveMediaCurrentDurationState(
            currentDuration: currentMediaDurationPosition.inSeconds);

        // Save current media total duration when the player is paused
        await AppDatabase.instance.saveMediaTotalDurationState(
            currentMediaTotalDuration: audioPlayer.duration?.inSeconds ?? 0);
      }

      // Update the play button when the player is playing or paused
      if (playerState.playing == false) {
        mediaIsPlaying = false;
      } else if (playerState.playing) {
        mediaIsPlaying = true;

        // Update the media current duration state when the player is playing
        await AppDatabase.instance.saveMediaCurrentDurationState(
            currentDuration: currentMediaDurationPosition.inSeconds);

        // Save current media total duration when the player is playing
        await AppDatabase.instance.saveMediaTotalDurationState(
            currentMediaTotalDuration: audioPlayer.duration?.inSeconds ?? 0);
      }
    },
  );

  // Get the current playlist index
  audioPlayer.playbackEventStream
      .map((sequenceState) => sequenceState.currentIndex)
      .distinct((prev, next) {
    return prev == next;
  }).listen((sourceIndex) {
    currentIndex = sourceIndex ?? 0;
  });
}

void audioPlayerPreviewListener() {
  // Check if the audioPlayerPreview is playing, paused, or stopped
  audioPlayerPreview.onPlayerStateChanged.listen(
    (audio_players.PlayerState state) {
      if (state == audio_players.PlayerState.playing) {
        isPlayerPreviewPlaying = true;
      } else if (state == audio_players.PlayerState.paused) {
        isPlayerPreviewPlaying = false;
      } else if (state == audio_players.PlayerState.stopped) {
        isPlayerPreviewPlaying = false;
      }
    },
  );
}

// Update and display the title, artist, album, and index of the media
void preLoadMediaName() {
  int? lastMediaCurrentIndex;

  audioPlayer.currentIndexStream.listen((index) async {
    if (lastMediaCurrentIndex != index) {
      lastMediaCurrentIndex = index;

      if (lastMediaCurrentIndex != null) {
        if (index == null) return; // The media hasn't been loaded yet
        if (index < 0 || index >= audioPlayer.sequence.length) return;
        final currentMediaItem = audioPlayer.sequence[index].tag as MediaItem;

        // Accessing the enum playedFromRoute from MediaItem extras
        mediaCurrentRouteType = currentMediaItem.extras?['playedFromRoute'];
        final totalMediaDuration = currentMediaItem.extras?['duration'];

        currentMediaTotalDuration = Duration(
          seconds: stringDurationToSeconds(totalMediaDuration),
        );

        // update the navigation buttons whenever the player changes the media index
        currentMediaNavigationRouteNotifier();
        currentMediaName = currentMediaItem.title;
        currentIndex = index;
        currentMediaNameNotifier();

        currentMediaDurationPositionNotifier();
        currentMediaTotalDurationNotifier();

        // // If the audioPlayer preload is false, do this:
        if (audioPlayer.processingState == ProcessingState.idle) {
          // Set media current duration to the UI
          // currentMediaDurationPosition = Duration.zero;
          currentMediaDurationPositionNotifier();

          sleekCircularSliderPosition =
              currentMediaDurationPosition.inSeconds.toDouble();
          sleekCircularSliderDuration =
              stringDurationToSeconds(totalMediaDuration).toDouble();

          // Update the media current duration
          await AppDatabase.instance.saveMediaCurrentDurationState(
              currentDuration: currentMediaDurationPosition.inSeconds.toInt());
        }

        //
        await AppDatabase.instance.saveMediaStateFromListener(
          currentIndex: currentIndex,
          currentMediaTotalDuration:
              stringDurationToSeconds(totalMediaDuration),
          playingFromPlaylist: playingFromPlaylist,
          currentPlayerSpeed: audioPlayer.speed,
        ); //

        // Update the media current duration
        await AppDatabase.instance.saveMediaCurrentDurationState(
            currentDuration: currentMediaDurationPosition.inSeconds.toInt());
      }
    }
  });
}

// Learning purposes
// Update only once and display the title, artist, album, and index of the media
Future<void> updateCurrentMediaNameOnlyOnce(BuildContext context) async {
  final index = audioPlayer.currentIndex;

  if (index == null) return; // The media hasn't been loaded yet
  if (index < 0 || index >= audioPlayer.sequence.length) return;
  final currentMediaItem = audioPlayer.sequence[index].tag as MediaItem;

  // Accessing the enum playedFromRoute from MediaItem extras
  mediaCurrentRouteType = currentMediaItem.extras?['playedFromRoute'];

  // update the navigation buttons whenever the player changes the media index
  currentMediaNavigationRouteNotifier();

  currentMediaName = currentMediaItem.title;
  if (context.mounted) {
    currentMediaArtistName =
        currentMediaItem.artist ?? AppLocalizations.of(context)!.unknown_artist;
  }
  if (context.mounted) {
    currentMediaAlbumName =
        currentMediaItem.album ?? AppLocalizations.of(context)!.unknown_album;
  }

  currentIndex = index;
  currentMediaNameNotifier();
}

// This func should be used on a flutter.initState or GetX.on_init_app();
void audioPlayerPreviewEventStateStreamNotifier() {
  audioPlayerPreview.onPositionChanged.listen(
    (position) {
      currentMediaDurationPositionPreview = position;
      sleekCircularSliderPositionPreview = position.inSeconds.toDouble();
    },
  );

  // Get the duration and the full duration of the media for the sleekCircularSlider
  audioPlayerPreview.onDurationChanged.listen(
    (duration) {
      currentMediaTotalDurationPreview = duration;
      sleekCircularSliderDurationPreview = duration.inSeconds.toDouble();
    },
  );
}
