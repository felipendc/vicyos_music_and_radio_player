import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class AppbarTitleForVMFP extends StatelessWidget {
  final String title;

  const AppbarTitleForVMFP({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      // color: Colors.grey,
      child: Text(
        title,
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
    );
  }
}
