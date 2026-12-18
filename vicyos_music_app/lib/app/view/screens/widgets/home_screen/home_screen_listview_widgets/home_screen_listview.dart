import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_subtitle_widget.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_title_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/models/folder_sources.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_folders_info_more.dart';
import 'package:vicyos_music/app/view/screens/folder_content_screen.dart';
import 'package:vicyos_music/app/view/screens/loading_screen.dart';
import 'package:vicyos_music/app/view/screens/widgets/home_screen/home_screen_listview_widgets/home_screen_folder_icon_listview.dart';
import 'package:vicyos_music/app/view/screens/widgets/home_screen/home_screen_listview_widgets/home_screen_trailing_listview.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class HomeScreenListview extends StatelessWidget {
  final FetchingMedia streamBuilderResult;
  const HomeScreenListview({super.key, required this.streamBuilderResult});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<void>(
      stream: currentMediaNameStreamController.stream,
      builder: (context, snapshot) {
        return FutureBuilder<List<FolderSources>>(
          future: AppDatabase.instance.getFolders(),
          builder: (context, snapshot) {
            final mediaFolderList = snapshot.data ?? [];

            return Expanded(
              flex: 1,
              child: (streamBuilderResult == FetchingMedia.done)
                  ? ListView.builder(
                      itemExtent: 67,
                      padding: const EdgeInsets.only(bottom: 112),
                      itemCount: mediaFolderList.length,
                      itemBuilder: (context, index) {
                        final folder = mediaFolderList[index];
                        final folderMediaType = folder.mediaTypeFilter;

                        return FutureBuilder(
                          future: AppDatabase.instance.getFolderContentByPath(
                            folder.folderPath,
                          ),
                          builder: (context, musicSnapshot) {
                            final folderMediaList = musicSnapshot.data ?? [];

                            return GestureDetector(
                              onLongPress: () async {
                                hideMiniPlayerNotifier(true);

                                showModalBottomSheet<void>(
                                  backgroundColor: Colors.transparent,
                                  context: context,
                                  builder: (BuildContext context) {
                                    return FolderToPlaylistBottomSheet(
                                      folderName: folder.folderName,
                                      folderPath: folder.folderPath,
                                      folderMediaList: folderMediaList,
                                      folderIndex: index,
                                    );
                                  },
                                ).whenComplete(() {
                                  if (deviceTypeIsSmartphone()) {
                                    if (mainPlayerIsOpen) {
                                      mainPlayerIsOpen = false;
                                    } else {
                                      // "When the bottom sheet is closed, send a signal to show the mini player again."
                                      hideMiniPlayerNotifier(false);
                                    }
                                  }
                                });
                              },
                              child: ListTile(
                                leading: FolderIcon(
                                  folderPath: folder.folderPath,
                                ),
                                title: ListviewTextTitle(
                                  title: folder.folderName,
                                ),
                                subtitle: ListviewTextSubtitle(
                                  subtitle:
                                      folderMediaType ==
                                          "MediaTypeFilter.audioOnly"
                                      ? AppLocalizations.of(
                                          context,
                                        )!.number_of_songs_in_folder(
                                          folder.folderSongCount,
                                        )
                                      : folderMediaType ==
                                            "MediaTypeFilter.videoOnly"
                                      ? AppLocalizations.of(
                                          context,
                                        )!.number_of_videos_in_folder(
                                          folder.folderVideoCount,
                                        )
                                      : "${AppLocalizations.of(context)!.number_of_songs_in_folder(folder.folderSongCount)} • ${AppLocalizations.of(context)!.number_of_videos_in_folder(folder.folderVideoCount)}",
                                ),
                                trailing: HomeScreenTrailingListview(
                                  folder: folder,
                                  index: index,
                                ),
                                onTap: () {
                                  if (isVicyosRadioRecordingsFolder(
                                        folder.folderPath,
                                      ) &&
                                      streamRecorder.isConvertingFile) {
                                    showConvertingFilesSnackBar(
                                      context: context,
                                      title: AppLocalizations.of(
                                        context,
                                      )!.finishing_audio_conversion,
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
                              ),
                            );
                          },
                        );
                      },
                    )
                  : LoadingScreen(currentStatus: streamBuilderResult),
            );
          },
        );
      },
    );
  }
}
