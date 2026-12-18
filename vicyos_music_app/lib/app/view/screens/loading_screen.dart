import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_remove_from_blacklist.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class LoadingScreen extends StatelessWidget {
  final FetchingMedia currentStatus;

  const LoadingScreen({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(
          height: 250,
        ),
        (currentStatus == FetchingMedia.fetching)
            ? Center(
                child: LoadingAnimationWidget.staggeredDotsWave(
                  size: 40,
                ),
              )
            : (currentStatus == FetchingMedia.noMediaFilesFound)
                ? Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Container(
                      color: TColor.bg,
                      child: Center(
                        child: Text(
                          textAlign: TextAlign.center,
                          AppLocalizations.of(context)!
                              .no_media_files_have_been_found,
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                    ),
                  )
                : (currentStatus == FetchingMedia.permissionDenied)
                    ? Column(
                        children: [
                          Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(left: 40, right: 40),
                              child: Container(
                                color: TColor.bg,
                                child: Center(
                                  child: Text(
                                    textAlign: TextAlign.center,
                                    AppLocalizations.of(context)!
                                        .no_media_permission_has_been_granted,
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          ElevatedButton(
                            child: Text(
                                textAlign: TextAlign.center,
                                AppLocalizations.of(context)!.grant_permission),
                            onPressed: () async {
                              appSettingsWasOpened = await openAppSettings();
                            },
                          )
                        ],
                      )
                    : (currentStatus == FetchingMedia.blocklistIsNotEmpty)
                        ? Column(
                            children: [
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 40, right: 40),
                                  child: Container(
                                    color: TColor.bg,
                                    child: Center(
                                      child: Text(
                                        textAlign: TextAlign.center,
                                        AppLocalizations.of(context)!
                                            .all_the_folders_are_in_the_blocklist,
                                        softWrap: true,
                                        overflow: TextOverflow.visible,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              ElevatedButton(
                                child: Text(
                                    textAlign: TextAlign.center,
                                    AppLocalizations.of(context)!
                                        .show_blocklist),
                                onPressed: () async {
                                  // Hide Mini Player
                                  hideMiniPlayerNotifier(true);

                                  await showModalBottomSheet<String>(
                                    backgroundColor: Colors.transparent,
                                    context: context,
                                    builder: (BuildContext context) {
                                      return RemoveFromBlacklistBottomSheet(
                                          showLoadingScreen: true);
                                    },
                                  ).whenComplete(() {
                                    // Show Mini Player
                                    hideMiniPlayerNotifier(false);
                                  });
                                },
                              )
                            ],
                          )
                        : Container(
                            color: TColor.bg,
                          )
      ],
    );
  }
}
