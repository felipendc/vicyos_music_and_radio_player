import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';

/// A reusable countdown timer.
///
/// Features:
/// - Can be instantiated without initial time
/// - Time can be set later using formatted string (HH:MM or HH:MM:SS)
/// - Start, pause, and reset controls
/// - UI update callback support
/// - Finish callback when countdown reaches zero
/// - Safe handling when reaching zero
class CountdownTimer {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  /// Called every time the remaining duration changes
  final ValueChanged<Duration>? onTimeChanged;

  /// Optional callback executed on every timer tick
  VoidCallback? _onUiUpdate;

  /// Creates a countdown timer without an initial time.
  /// Time must be set manually before starting.
  CountdownTimer({
    this.onTimeChanged,
  });

  // ===================== GETTERS =====================

  /// Returns the remaining time
  Duration get remaining => _remaining;

  /// Returns true if the timer is currently running
  bool get isRunning => _timer?.isActive ?? false;

  /// Returns the remaining time formatted as HH:MM:SS
  String get formattedTime {
    final hours = _remaining.inHours.toString().padLeft(2, '0');
    final minutes = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    if (hours == "00") {
      return '$minutes:$seconds';
    } else {
      return '$hours:$minutes:$seconds';
    }
  }

  // ===================== UI UPDATE =====================

  /// Registers a callback executed on every timer tick.
  /// Typically used to trigger UI updates or streams.
  void setUiUpdater() {
    _onUiUpdate = () {
      sleepTimerPlayerScreenIconCountDownNotifier();
    };
  }

  /// Registers a callback executed when the countdown reaches zero.
  void _handleFinish() {
    showSleepTimerPlayerScreenIconNotifier(false);

    if (audioPlayer.playing) {
      audioPlayer.pause();
    }
    if (radioPlayer.playing) {
      turnOffRadioStation();
    }
    if (flutterSoundPlayer.isPlaying) {
      flutterSoundPlayer.pausePlayer();
    }
    audioPlayerPreview.pause();
  }

  // ===================== TIMER CONTROL =====================

  /// Starts the countdown timer.
  /// If the remaining time is zero, nothing happens.
  void start() {
    if (isRunning || _remaining.inSeconds <= 0) return;

    showSleepTimerPlayerScreenIconNotifier(true);
    setUiUpdater();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining.inSeconds <= 1) {
        _remaining = Duration.zero;

        onTimeChanged?.call(_remaining);
        _onUiUpdate?.call();

        pause();

        /// Internal finish logic
        _handleFinish();

        return;
      }

      _remaining -= const Duration(seconds: 1);

      onTimeChanged?.call(_remaining);
      _onUiUpdate?.call();
    });
  }

  /// Pauses the countdown timer without resetting the remaining time
  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  /// Stops the timer and resets the remaining time to zero
  void reset() {
    showSleepTimerPlayerScreenIconNotifier(false);
    pause();
    _remaining = Duration.zero;
    onTimeChanged?.call(_remaining);
    _onUiUpdate?.call();
  }

  // ===================== TIME SETTERS =====================

  /// Sets the remaining time using HH:MM or HH:MM:SS format.
  ///
  /// Examples:
  /// - "00:01"
  /// - "01:30"
  /// - "02:15:45"
  void setTimeFromFormatted(String time) {
    _remaining = _parseFormattedTime(time);
    onTimeChanged?.call(_remaining);
    _onUiUpdate?.call();
  }

  /// Sets the remaining time manually using hours, minutes and seconds.
  void setTime({
    int hours = 0,
    int minutes = 0,
    int seconds = 0,
  }) {
    _remaining = Duration(
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );

    onTimeChanged?.call(_remaining);
    _onUiUpdate?.call();
  }

  // ===================== INTERNAL HELPERS =====================

  /// Parses a formatted time string (HH:MM or HH:MM:SS)
  /// and converts it into a Duration.
  Duration _parseFormattedTime(String time) {
    final parts = time.split(':');

    if (parts.length < 2 || parts.length > 3) {
      throw FormatException(
        'Invalid time format. Expected HH:MM or HH:MM:SS',
      );
    }

    final hours = int.parse(parts[0]);
    final minutes = int.parse(parts[1]);
    final seconds = parts.length == 3 ? int.parse(parts[2]) : 0;

    return Duration(
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );
  }

  /// Releases timer resources
  void dispose() {
    pause();
  }
}
