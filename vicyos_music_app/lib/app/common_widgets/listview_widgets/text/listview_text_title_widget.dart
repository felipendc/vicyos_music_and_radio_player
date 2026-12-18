import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class ListviewTextTitle extends StatelessWidget {
  final String title;
  const ListviewTextTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.start,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: "RobotoRegular",
        // fontWeight: FontWeight.w400,
        fontVariations: [
          FontVariation('wdth', 100),
          FontVariation('wght', 495),
        ],
        letterSpacing: 0.2,
        color: TColor.lightGray,
        fontSize: 18,
      ),
    );
  }
}
