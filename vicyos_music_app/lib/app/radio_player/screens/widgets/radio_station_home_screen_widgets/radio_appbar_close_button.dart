import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';

class RadioAppbarCloseButton extends StatelessWidget {
  final Color? iconColor;
  RadioAppbarCloseButton({
    super.key,
    Color? iconColor,
  }) : iconColor = iconColor ?? TColor.lightGray;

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
          onPressed: () async {
            hideMiniPlayerNotifier(true);

            Navigator.pop(context);
          },
          icon: Image.asset(
            "assets/img/menu/arrow_back_ios.png",
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
