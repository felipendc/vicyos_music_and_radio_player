import "package:material_ui/material_ui.dart";
import 'package:just_audio/just_audio.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'dart:math' as math;

// IMPORTANT NOTE:
// This music_visualizer was created by Rajkumar07793,
// Original link: https://github.com/Rajkumar07793/music_visualizer_package

// The error: '_debugLifecycleState != _ElementLifecycle.defunct': is not true error
// was fixed thanks to https://github.com/AsjadSiddiqui

// I've just applied the fix and adapted it to my music app.


class RadioMusicVisualizer extends StatefulWidget {
  final int barCount;
  final Curve curve;

  const RadioMusicVisualizer({
    super.key,
    required this.barCount,
    this.curve = Curves.easeInQuad,
  }) : assert(barCount >= 0);

  @override
  State<RadioMusicVisualizer> createState() => _RadioMusicVisualizerState();
}

class _RadioMusicVisualizerState extends State<RadioMusicVisualizer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const List<int> _durations = [900, 700, 600, 800, 500];
  static const double _barWidth = 3.0;
  static const double _maxBarHeight = 50.0;

  late final AnimationController _controller;
  late final List<Color> _colors;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _colors = [
      TColor.focus,
      TColor.secondaryEnd,
      TColor.focusStart,
      Colors.blue[900]!,
    ];

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 504000),
    )..repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  bool get _isActive {
    final state = radioPlayer.playerState.processingState;
    return !(state == ProcessingState.loading ||
        state == ProcessingState.buffering ||
        isRadioPaused ||
        !isRadioOn ||
        isRadioStopped);
  }

  @override
  Widget build(BuildContext context) {
    final totalMs = _controller.duration!.inMilliseconds.toDouble();

    return RepaintBoundary(
      child: SizedBox(
        height: _maxBarHeight,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _RadioVisualizerPainter(
                timeMs: _controller.value * totalMs,
                barCount: widget.barCount,
                curve: widget.curve,
                durations: _durations,
                colors: _colors,
                barWidth: _barWidth,
                maxBarHeight: _maxBarHeight,
                isActive: _isActive,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RadioVisualizerPainter extends CustomPainter {
  final double timeMs;
  final int barCount;
  final Curve curve;
  final List<int> durations;
  final List<Color> colors;
  final double barWidth;
  final double maxBarHeight;
  final bool isActive;

  _RadioVisualizerPainter({
    required this.timeMs,
    required this.barCount,
    required this.curve,
    required this.durations,
    required this.colors,
    required this.barWidth,
    required this.maxBarHeight,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (barCount <= 0 || durations.isEmpty || colors.isEmpty) return;

    final spacing = barCount > 1
        ? math.max(0.0, (size.width - (barCount * barWidth)) / (barCount - 1))
        : 0.0;
    final totalRowWidth = (barCount * barWidth) + ((barCount - 1) * spacing);
    final startX = math.max(0.0, (size.width - totalRowWidth) / 2.0);
    final centerY = size.height / 2.0;

    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < barCount; i++) {
      final barDuration = durations[i % durations.length].toDouble();
      final cycleDuration = barDuration * 2.0;
      final cyclePosition = timeMs % cycleDuration;

      final rawProgress = cyclePosition <= barDuration
          ? cyclePosition / barDuration
          : 1.0 - ((cyclePosition - barDuration) / barDuration);

      final progress = curve.transform(rawProgress.clamp(0.0, 1.0));
      final height = isActive
          ? maxBarHeight * progress
          : 10.0 + (10.0 * progress);

      final clampedHeight = height.clamp(barWidth, size.height);
      final left = startX + i * (barWidth + spacing);
      final top = centerY - (clampedHeight / 2.0);

      paint.color = colors[i % colors.length];

      final rect = Rect.fromLTWH(left, top, barWidth, clampedHeight);
      final radius = Radius.circular(barWidth / 2.0);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadioVisualizerPainter oldDelegate) {
    return oldDelegate.timeMs != timeMs ||
        oldDelegate.barCount != barCount ||
        oldDelegate.curve != curve ||
        oldDelegate.isActive != isActive ||
        oldDelegate.colors != colors;
  }
}