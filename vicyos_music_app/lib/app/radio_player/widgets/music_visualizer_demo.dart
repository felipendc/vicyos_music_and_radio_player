import "package:material_ui/material_ui.dart";
import "package:vicyos_music/app/color_palette/color_extension.dart";

// IMPORTANT NOTE:
// This music_visualizer was created by Rajkumar07793,
// Original link: https://github.com/Rajkumar07793/music_visualizer_package

// The error: '_debugLifecycleState != _ElementLifecycle.defunct': is not true error
// was fixed thanks to https://github.com/AsjadSiddiqui

// I've just applied the fix and adapted it to my music app.

class MusicVisualizerDemo extends StatefulWidget {
  final int barCount;
  final Curve curve;
  final bool isPlaying;

  const MusicVisualizerDemo({
    super.key,
    required this.barCount,
    this.curve = Curves.easeInQuad,
    required this.isPlaying,
  });

  @override
  State<MusicVisualizerDemo> createState() => _MusicVisualizerDemoState();
}

class _MusicVisualizerDemoState extends State<MusicVisualizerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 504000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<int> duration = const [900, 700, 600, 800, 500];

    final List<Color> colors = [
      TColor.focus,
      TColor.secondaryEnd,
      TColor.focusStart,
      Colors.blue[900]!,
    ];

    return RepaintBoundary(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List<Widget>.generate(
          widget.barCount,
          (index) => VisualComponent(
            controller: _controller,
            curve: widget.curve,
            duration: duration[index % duration.length],
            color: colors[index % colors.length],
            isPlaying: widget.isPlaying,
          ),
        ),
      ),
    );
  }
}

class VisualComponent extends StatelessWidget {
  final AnimationController controller;
  final int duration;
  final Color color;
  final Curve curve;
  final bool isPlaying;

  const VisualComponent({
    super.key,
    required this.controller,
    required this.duration,
    required this.color,
    required this.curve,
    required this.isPlaying,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final double time =
            controller.value * controller.duration!.inMilliseconds;

        final double cycleDuration = duration * 2.0;

        final double cyclePosition = time % cycleDuration;

        double progress;

        if (cyclePosition <= duration) {
          progress = cyclePosition / duration;
        } else {
          progress = 1 - ((cyclePosition - duration) / duration);
        }

        progress = curve.transform(progress.clamp(0.0, 1.0));

        final double height = isPlaying ? 50 * progress : 10 + (10 * progress);

        final double scaleY = (height / 50).clamp(0.01, 1.0);

        const double radiusX = 1.5;

        final double radiusY = (radiusX / scaleY).clamp(radiusX, 25.0);

        return SizedBox(
          width: 3,
          height: 50,
          child: Align(
            alignment: Alignment.center,
            child: Transform.scale(
              alignment: Alignment.center,
              scaleY: scaleY,
              child: Container(
                width: 3,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.all(
                    Radius.elliptical(radiusX, radiusY),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}