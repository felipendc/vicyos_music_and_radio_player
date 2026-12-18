import 'dart:async';

import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';

class ThirtySecondsIncrementDecrementTimer {
  Timer? _timer;
  int _secondsDecrement = 30;
  int _secondsIncrement = 0;

  ThirtySecondsIncrementDecrementTimer() {
    _start();
  }

  void _start() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      tenSecLoopNotifier();

      // Increment
      if (_secondsDecrement == 0) {
        _secondsDecrement = 30; // restart loop
      } else {
        _secondsDecrement--;
      }

      // Decrement
      if (_secondsIncrement == 30) {
        _secondsIncrement = 0; // restart
      } else {
        _secondsIncrement++;
      }
    });
  }

  String get timeIncrement {
    final minutes = _secondsIncrement ~/ 60;
    final seconds = _secondsIncrement % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String get timeDecrement {
    final minutes = _secondsDecrement ~/ 60;
    final seconds = _secondsDecrement % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}

class UpdateColorTimer {
  Timer? _timer;
  bool _isTurnedOn = false;

  UpdateColorTimer() {
    _start();
  }

  void _start() {
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      animateRadioPowerButtonDemoNotifier();

      _isTurnedOn = !_isTurnedOn; // Invert its value
    });
  }

  bool get isTurnedOn {
    return _isTurnedOn;
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
