import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';

class FolderIcon extends StatelessWidget {
  final String folderPath;
  const FolderIcon({
    super.key,
    required this.folderPath,
  });

  @override
  Widget build(BuildContext context) {
    return (currentMediaHasSameFolderPath(folderPath: folderPath))
        ? Padding(
            padding: const EdgeInsets.only(left: 2.0),
            child: Stack(
              children: [
                Icon(
                  Icons.folder,
                  color: TColor.darkGray,
                  size: 51,
                ),
                Padding(
                  padding:
                      const EdgeInsets.only(top: 22.0, left: 10.8, bottom: 0.0),
                  child: SizedBox(
                    height: 13,
                    width: 30,
                    child: MusicVisualizer(
                      barCount: 6,
                    ),
                  ),
                ),
              ],
            ),
          )
        : Icon(
            Icons.folder,
            color: TColor.focusSecondary,
            size: 46,
          );
  }
}
