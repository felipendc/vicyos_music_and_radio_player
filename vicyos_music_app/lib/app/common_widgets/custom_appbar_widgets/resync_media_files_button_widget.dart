import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';

class ResyncMediaFilesButton extends StatelessWidget {
  const ResyncMediaFilesButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: deviceTypeIsTablet() ? 130 * 0.32 : 40,
        height: deviceTypeIsTablet() ? 130 * 0.32 : 40,
        child: IconButton(
          splashRadius: 20,
          iconSize: 10,
          onPressed: () async {
            await startSyncingMediaFiles(isFromMediaWatcherListener: false);
            rebuildHomePageFolderListNotifier(FetchingMedia.done);
          },
          icon: Image.asset(
            "assets/img/menu/autorenew.png",
            color: TColor.lightGray,
          ),
        ),
      ),
    );
  }
}
