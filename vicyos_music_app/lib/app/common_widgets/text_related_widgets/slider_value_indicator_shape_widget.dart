import 'package:material_ui/material_ui.dart';

class CircleValueIndicatorShape extends SliderComponentShape {
  final double radius;

  const CircleValueIndicatorShape({this.radius = 6.5});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(radius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    final paint = Paint()
      ..color = sliderTheme.valueIndicatorColor ?? Colors.black;

    // Circle
    canvas.drawCircle(center, radius, paint);

    // Text in the center
    labelPainter.paint(
      canvas,
      center -
          Offset(
            labelPainter.width / 2,
            labelPainter.height / 2,
          ),
    );
  }
}
