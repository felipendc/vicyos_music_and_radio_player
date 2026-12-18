import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/models/folder_sources.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/view/screens/folder_content_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class HomeScreenTrailingListview extends StatelessWidget {
  final FolderSources folder;
  final int index;
  const HomeScreenTrailingListview({
    super.key,
    required this.folder,
    required this.index,
  });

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
            if (isVicyosRadioRecordingsFolder(folder.folderPath) &&
                streamRecorder.isConvertingFile) {
              showConvertingFilesSnackBar(
                context: context,
                title: AppLocalizations.of(context)!.finishing_audio_conversion,
                message: AppLocalizations.of(
                  context,
                )!.this_folder_will_be_updated_soon,
              );
            }
            Navigator.push(
              context,
              slideRightLeftTransition(
                FolderContentScreen(
                  folderName: folder.folderName,
                  folderPath: folder.folderPath,
                  folderIndex: index,
                  folderMediaList: folder.mediaPathList,
                ),
              ),
            );
          },
          icon: Image.asset(
            height: 56,
            "assets/img/menu/arrow_forward_ios.png",

            color: TColor.lightGray,
          ),
        ),
      ),
    );
  }
}
