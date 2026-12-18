import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/radio_helpers/radio_scrollbar/scroll_controller.dart';

class RadioTabBarLeftArrow extends StatelessWidget {
  const RadioTabBarLeftArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: radioCountriesNavBarScrollStreamController.stream,
      builder: (context, asyncSnapshot) {
        return canScrollLeft
            ? Positioned(
                left: 0,
                top: 0,
                bottom: 5,
                child: Icon(size: 30, Icons.chevron_left, color: TColor.focus),
              )
            : Container();
      },
    );
  }
}

class RadioTabBarRightArrow extends StatelessWidget {
  const RadioTabBarRightArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: radioCountriesNavBarScrollStreamController.stream,
      builder: (context, asyncSnapshot) {
        return canScrollRight
            ? Positioned(
                right: 0,
                top: 0,
                bottom: 5,
                child: Icon(size: 30, Icons.chevron_right, color: TColor.focus),
              )
            : Container();
      },
    );
  }
}
