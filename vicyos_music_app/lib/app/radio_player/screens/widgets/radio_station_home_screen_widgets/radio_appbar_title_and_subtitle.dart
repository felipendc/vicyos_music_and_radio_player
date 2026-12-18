import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class RadioAppbarTitleAndSubtitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const RadioAppbarTitleAndSubtitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: TColor.primaryText28.withValues(alpha: 0.84),
              fontSize: 14,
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
          SizedBox(
            height: 26,
            child: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: TColor.primaryText.withValues(alpha: 0.84),
                fontSize: 21,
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
          ),
        ],
      ),
    );
  }
}
