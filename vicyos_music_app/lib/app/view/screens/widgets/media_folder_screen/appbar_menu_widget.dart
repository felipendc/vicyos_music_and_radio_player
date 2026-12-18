import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_folders_info_more.dart';
import 'package:vicyos_music/database/database.dart';

class FolderContentAppbarMenu extends StatelessWidget {
  final String folderName;
  final String folderPath;
  final int folderIndex;

  const FolderContentAppbarMenu({
    super.key,
    required this.folderName,
    required this.folderPath,
    required this.folderIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: 45,
        height: 45,
        child: FutureBuilder(
            future: AppDatabase.instance.getFolderContentByPath(folderPath),
            builder: (context, musicSnapshot) {
              final mediaList = musicSnapshot.data ?? [];

              return IconButton(
                splashRadius: 20,
                iconSize: 10,
                onPressed: () async {
                  hideMiniPlayerNotifier(true);

                  showModalBottomSheet<void>(
                    backgroundColor: Colors.transparent,
                    context: context,
                    builder: (BuildContext context) {
                      return FolderToPlaylistBottomSheet(
                        folderName: folderName,
                        folderPath: folderPath,
                        folderIndex: folderIndex,
                        folderMediaList: mediaList,
                      );
                    },
                  ).whenComplete(
                    () {
                      if (deviceTypeIsSmartphone()) {
                        if (mainPlayerIsOpen) {
                          hideMiniPlayerNotifier(true);
                        } else {
                          // "When the bottom sheet is closed, send a signal to show the mini player again."
                          hideMiniPlayerNotifier(false);
                        }
                      }
                    },
                  );
                },
                icon: Image.asset(
                  "assets/img/menu/menu_open.png",
                  color: TColor.lightGray,
                ),
              );
            }),
      ),
    );
  }
}
