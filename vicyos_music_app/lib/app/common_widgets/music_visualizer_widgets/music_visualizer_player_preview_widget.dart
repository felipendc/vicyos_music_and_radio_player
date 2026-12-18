import "package:material_ui/material_ui.dart";
import "package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart";
import 'dart:math' as math;

class VisualizerFlutterSoundPlayerPreview extends StatefulWidget {
  final List<Color> colors;
  final List<int> duration;
  final int barCount;
  final Curve curve;

  const VisualizerFlutterSoundPlayerPreview({
    super.key,
    required this.colors,
    required this.duration,
    required this.barCount,
    this.curve = Curves.easeInQuad,
  }) : assert(barCount >= 0);

  @override
  State<VisualizerFlutterSoundPlayerPreview> createState() =>
      _VisualizerFlutterSoundPlayerPreviewState();
}

class _VisualizerFlutterSoundPlayerPreviewState
    extends State<VisualizerFlutterSoundPlayerPreview>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const double _barWidth = 3.0;
  static const double _maxBarHeight = 50.0;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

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
              painter: _SoundPreviewPainter(
                timeMs: _controller.value * totalMs,
                barCount: widget.barCount,
                curve: widget.curve,
                durations: widget.duration,
                colors: widget.colors,
                barWidth: _barWidth,
                maxBarHeight: _maxBarHeight,
                isPlaying: flutterSoundPlayer.isPlaying,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SoundPreviewPainter extends CustomPainter {
  final double timeMs;
  final int barCount;
  final Curve curve;
  final List<int> durations;
  final List<Color> colors;
  final double barWidth;
  final double maxBarHeight;
  final bool isPlaying;

  _SoundPreviewPainter({
    required this.timeMs,
    required this.barCount,
    required this.curve,
    required this.durations,
    required this.colors,
    required this.barWidth,
    required this.maxBarHeight,
    required this.isPlaying,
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
      final height = isPlaying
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
  bool shouldRepaint(covariant _SoundPreviewPainter oldDelegate) {
    return oldDelegate.timeMs != timeMs ||
        oldDelegate.barCount != barCount ||
        oldDelegate.curve != curve ||
        oldDelegate.isPlaying != isPlaying ||
        oldDelegate.colors != colors ||
        oldDelegate.durations != durations;
  }
}