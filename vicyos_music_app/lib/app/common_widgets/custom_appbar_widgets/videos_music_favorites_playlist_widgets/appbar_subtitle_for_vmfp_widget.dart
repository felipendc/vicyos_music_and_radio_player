import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class AppbarSubtitleForVmfp extends StatelessWidget {
  final String subtitle;

  const AppbarSubtitleForVmfp({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Text(
      subtitle,
      style: TextStyle(
        color: TColor.primaryText28.withValues(alpha: 0.84),
        fontSize: 15,
        fontWeight: FontWeight.w400,
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: 0.2),
            offset: Offset(1, 1),
            blurRadius: 3,
          ),
        ],
      ),
    );
  }
}
