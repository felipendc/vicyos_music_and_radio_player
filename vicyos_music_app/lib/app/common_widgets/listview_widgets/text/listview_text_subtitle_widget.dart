import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class ListviewTextSubtitle extends StatelessWidget {
  final String subtitle;
  const ListviewTextSubtitle({super.key, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Text(
      subtitle,
      textAlign: TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: "RobotoRegular",
        color: TColor.secondaryText,
        fontSize: 15,
      ),
    );
  }
}
