import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/services/native_delete_media.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class DeleteMediaConfirmationDialog extends StatelessWidget {
  final dynamic mediaPath;

  const DeleteMediaConfirmationDialog({super.key, required this.mediaPath});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(25),
        bottom: Radius.circular(0),
      ),
      child: Container(
        color: TColor.bg,
        height: media.height * 0.3, // Adjust the height as needed
        padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context)!.delete_from_device_all_capitalized,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: TColor.org,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 30),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppLocalizations.of(context)!.are_you_sure,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: TColor.primaryText80,
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FloatingActionButton.extended(
                      label: Padding(
                        padding: const EdgeInsets.only(left: 15, right: 15),
                        child: Text(
                          AppLocalizations.of(context)!.cancel,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: TColor.primaryText80,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context, "canceled");
                      },
                      backgroundColor: TColor.darkGray,
                    ),
                    const SizedBox(width: 20),
                    FloatingActionButton.extended(
                      label: Padding(
                        padding: const EdgeInsets.only(left: 15, right: 15),
                        child: Text(
                          AppLocalizations.of(context)!.delete,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: TColor.primaryText,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      onPressed: () async {
                        Future.microtask(() async {
                          if (mediaPath is String) {
                            bool deleteFileResult =
                                await NativeMediaDelete.deleteAudio(
                                  mediaPath.toString(),
                                );

                            final fileWasDeleted = deleteFileResult
                                ? "Files deleted successfully"
                                : "Files not deleted";

                            if (deleteFileResult) {
                              if (context.mounted) {
                                await deleteMediaFromStorage(
                                  context: context,
                                  wasDeleted: fileWasDeleted,
                                  mediaPath: mediaPath,
                                );
                              }
                            }

                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          } else if (mediaPath is Set<MediaInfo>) {
                            Set<MediaInfo> selectedItemsTemp = {};
                            int filesDeletedCounter = 0;
                            Set<MediaInfo> notDeletedMedia = {};

                            for (MediaInfo media in mediaPath) {
                              selectedItemsTemp.add(media);

                              bool deleteFileResult =
                                  await NativeMediaDelete.deleteAudio(
                                    media.path,
                                  );

                              final fileWasDeleted = deleteFileResult
                                  ? "Files deleted successfully"
                                  : "Files not deleted";

                              if (deleteFileResult) {
                                filesDeletedCounter++;

                                if (context.mounted) {
                                  await deleteMediaFromStorage(
                                    context: context,
                                    wasDeleted: fileWasDeleted,
                                    mediaPath: media.path,
                                    multipleFiles: true,
                                  );
                                }
                              } else {
                                notDeletedMedia.add(media);
                              }
                            }

                            // Close Delete confirmation botton sheet
                            // if no file was deleted
                            if (filesDeletedCounter == 0) {
                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            }

                            // Remove the media the user didn't delete
                            // from the selected items temp list to
                            // avoid deleting them accidentally...
                            for (MediaInfo media in notDeletedMedia) {
                              selectedItemsTemp.remove(media);
                              selectedItemsFromMultiselectionScreen.remove(
                                media,
                              );
                              // Rebuild the top Container and the listview only
                            }
                            rebuildMultiSelectionScreenNotifier(
                              FetchingMedia.done,
                            );

                            if (filesDeletedCounter > 0) {
                              if (context.mounted) {
                                showFileDeletedMessageSnackBar(
                                  context,
                                  AppLocalizations.of(
                                    context,
                                  )!.song_plural(filesDeletedCounter),
                                  AppLocalizations.of(
                                    context,
                                  )!.deleted_successfully_plural(
                                    filesDeletedCounter,
                                  ),
                                );
                              }
                            }

                            //------------------------------------------
                            for (MediaInfo media in selectedItemsTemp) {
                              selectedItemsFromMultiselectionScreen.remove(
                                media,
                              );
                              mediaModelListGlobal.remove(media);

                              // Rebuild the top Container and the listview only
                              rebuildMultiSelectionScreenNotifier(
                                FetchingMedia.done,
                              );
                            }
                            //-----------------------------------------

                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          }
                        });
                      },
                      backgroundColor: TColor.darkGray,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
