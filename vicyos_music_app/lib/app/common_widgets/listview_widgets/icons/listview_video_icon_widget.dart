import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';

class ListviewVideoIcon extends StatelessWidget {
  final String mediaPath;
  const ListviewVideoIcon({
    super.key,
    required this.mediaPath,
  });

  @override
  Widget build(BuildContext context) {
    return (mediaPath == currentMediaFullPath)
        ? Padding(
            padding: const EdgeInsets.only(top: 10.0, left: 5.0, bottom: 10.0),
            child: SizedBox(
              height: 27,
              width: 30,
              child: MusicVisualizer(
                barCount: 6,
              ),
            ),
          )
        : Image.asset(
            "assets/img/media_icons/movie_56dp.png",
            width: 36,
            height: 36,
            color: TColor.focus,
          );
  }
}
