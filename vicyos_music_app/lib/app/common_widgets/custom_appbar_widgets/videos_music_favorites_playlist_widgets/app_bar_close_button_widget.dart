import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class AppBarCloseButton extends StatelessWidget {
  const AppBarCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: 35,
        height: 35,
        child: IconButton(
          splashRadius: 20,
          iconSize: 10,
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Image.asset(
            "assets/img/menu/arrow_back_ios.png",
            color: TColor.lightGray,
          ),
        ),
      ),
    );
  }
}
