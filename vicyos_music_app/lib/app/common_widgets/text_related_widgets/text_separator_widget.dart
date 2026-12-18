import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class TextSeparator extends StatelessWidget {
  const TextSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      "  •  ",
      style: TextStyle(
        letterSpacing: -0.3,
        color: TColor.secondaryText,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
