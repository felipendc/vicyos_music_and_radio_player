import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class AppbarTitleAndSubtitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const AppbarTitleAndSubtitle(
      {super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 25, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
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
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: TColor.primaryText.withValues(alpha: 0.84),
              fontSize: 20,
              fontWeight: FontWeight.w600,
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  spreadRadius: 5,
                  blurRadius: 8,
                  offset: Offset(2, 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
