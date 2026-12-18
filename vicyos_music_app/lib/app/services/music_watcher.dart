import 'dart:async';

import 'package:flutter/services.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';

class MusicWatcher {
  // -------------------- Creating a Singleton --------------------
  // Private constructor
  MusicWatcher._();

  // Unique global instance
  static final MusicWatcher instance = MusicWatcher._();

  // ---------------------------------------------------------------

  static const _channel = EventChannel('mediastore_music_changes');

  StreamSubscription? _sub;
  Timer? _debounceTimer;

  bool _hasReceivedFirstEvent = false;

  void start() {
    if (_sub != null) return;

    _sub = _channel.receiveBroadcastStream().listen((event) {
      // Flag that the stream has started emitting events
      if (!_hasReceivedFirstEvent) {
        _hasReceivedFirstEvent = true;
      }

      // Cancel the previous timer
      _debounceTimer?.cancel();

      // Create a new 2-second timer
      _debounceTimer = Timer(const Duration(seconds: 2), () async {
        // I will only run if the stream has emitted a real value
        if (_hasReceivedFirstEvent) {
          await startSyncingMediaFiles(isFromMediaWatcherListener: true);
        }
      });
    });
  }

  void stop() {
    _debounceTimer?.cancel();
    _debounceTimer = null;

    _sub?.cancel();
    _sub = null;

    _hasReceivedFirstEvent = false;
  }
}
