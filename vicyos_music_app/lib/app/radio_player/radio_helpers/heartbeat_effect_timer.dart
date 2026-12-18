import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';

class HeartbeatEffectTimer {
  Timer? _timer;
  bool _isRunning = false;

  /// Speed multiplier
  /// 1.0 = normal
  /// 1.5 = slow
  /// 2.0 = slower
  final double _speed;

  final bool _isDemo;

  late double _heartSize = _isDemo ? 32.4 : 23.4;

  bool value = false;
  Color _heartBeatColor = Colors.white70;

  double get heartSize => _heartSize;
  Color get heartBeatColor => _heartBeatColor;

  HeartbeatEffectTimer({
    this._speed = 1.7,
    required this._isDemo,
  });

  Duration _ms(int ms) => Duration(milliseconds: (ms * _speed).toInt());

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _run();
  }

  void stop() {
    _timer?.cancel();
    _isRunning = false;
    _heartBeatColor = Colors.white70;
    _heartSize = _isDemo ? 32.4 : 23.4;

    _isDemo
        ? heartBeatEffectIAPNotifier()
        : heartBeatEffectNotifier(RadioRoute.stationList);
  }

  void _run() {
    if (!_isRunning) return;

    // 1
    _setState(true, TColor.focus, _isDemo ? 34 : 25);

    _timer = Timer(_ms(170), () {
      if (!_isRunning) return;

      // 2
      _setState(false, Colors.white70, _isDemo ? 32.4 : 23.4);

      _timer = Timer(_ms(170), () {
        if (!_isRunning) return;

        // 3
        _setState(true, TColor.focus, _isDemo ? 34 : 25);

        _timer = Timer(_ms(170), () {
          if (!_isRunning) return;

          // 4 (long pause)
          _setState(false, Colors.white70, _isDemo ? 32.4 : 23.4);

          _timer = Timer(_ms(600), () {
            _run();
          });
        });
      });
    });
  }

  void _setState(bool newValue, Color color, double heartSize) {
    value = newValue;
    _heartBeatColor = color;
    _isDemo
        ? heartBeatEffectIAPNotifier()
        : heartBeatEffectNotifier(RadioRoute.favorites);

    _heartSize = heartSize;
  }
}
