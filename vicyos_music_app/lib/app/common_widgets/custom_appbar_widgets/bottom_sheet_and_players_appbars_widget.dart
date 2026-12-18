import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_players_appbar_actions.dart';
import 'package:vicyos_music/app/view/screens/tablet_main_player_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

AppBar mainPlayerViewAppBarTablet({
  required BuildContext context,
  required String audioRoute,
}) {
  return AppBar(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(5)),
    ),
    toolbarHeight: 60,
    elevation: 0,
    automaticallyImplyLeading: false,
    centerTitle: true,
    backgroundColor: TColor.bg,
    title: StreamBuilder(
      stream: switchingToRadioStreamController.stream,
      builder: (context, asyncSnapshot) {
        return Text(
          isRadioOn
              ? AppLocalizations.of(context)!.vicyos_radio
              : AppLocalizations.of(context)!.vicyos_music,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: TColor.primaryText80,
            fontSize: 23,
          ),
        );
      },
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: SizedBox(
            width: 50,
            height: 50,
            child: IconButton(
              splashRadius: 20,
              icon: Image.asset("assets/img/menu/more_horiz.png"),
              onPressed: () async {
                if (isRadioOn) {
                } else {
                  if (audioPlayer.audioSources.isEmpty) {
                  } else {
                    final mediaIsFavorite = await AppDatabase.instance
                        .isFavorite(currentMediaFullPath);

                    // Get the AudioInfo model of the file path from db, and return its mediaType
                    final String getMediaType =
                        await (AppDatabase.instance.returnMediaPathAsModel(
                          currentMediaFullPath,
                        )).then((type) {
                          return type.first.mediaType;
                        });
                    if (context.mounted) {
                      showModalBottomSheet<void>(
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        context: context,
                        builder: (BuildContext context) {
                          playerPreviewAppBarActionsBottomSheetTabletContext =
                              ModalRoute.of(context);
                          return PlayerPreviewAppBarActionsBottomSheet(
                            mediaIsFavorite: mediaIsFavorite,
                            fullFilePath: currentMediaFullPath,
                            audioRoute: audioRoute,
                            mediaType: getMediaType,
                          );
                        },
                      ).whenComplete(() {
                        radioPlayerPlaybackSpeedBottomSheetTabletContext = null;
                      });
                    }
                  }
                }
              },
            ),
          ),
        ),
      ),
    ],
  );
}

AppBar mainPlayerViewAppBar({
  required BuildContext context,
  required String audioRoute,
}) {
  return AppBar(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(5)),
    ),
    toolbarHeight: 60,
    elevation: 0,
    automaticallyImplyLeading: false,
    leading: SizedBox(
      width: 45,
      height: 45,
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: IconButton(
          splashRadius: 20,
          icon: Image.asset("assets/img/menu/keyboard_arrow_down.png"),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
    ),
    centerTitle: true,
    backgroundColor: TColor.bg,
    title: Text(
      AppLocalizations.of(context)!.vicyos_music,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: FontWeight.w900,
        color: TColor.primaryText80,
        fontSize: 23,
      ),
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: SizedBox(
            width: 50,
            height: 50,
            child: IconButton(
              splashRadius: 20,
              icon: Image.asset("assets/img/menu/more_horiz.png"),
              onPressed: () async {
                if (audioPlayer.audioSources.isEmpty) {
                } else {
                  final mediaIsFavorite = await AppDatabase.instance.isFavorite(
                    currentMediaFullPath,
                  );

                  // Get the AudioInfo model of the file path from db, and return its mediaType
                  final String getMediaType =
                      await (AppDatabase.instance.returnMediaPathAsModel(
                        currentMediaFullPath,
                      )).then((type) {
                        return type.first.mediaType;
                      });

                  if (context.mounted) {
                    showModalBottomSheet<void>(
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      context: context,
                      builder: (BuildContext context) {
                        return PlayerPreviewAppBarActionsBottomSheet(
                          mediaIsFavorite: mediaIsFavorite,
                          fullFilePath: currentMediaFullPath,
                          audioRoute: audioRoute,
                          mediaType: getMediaType,
                        );
                      },
                    );
                  }
                }
              },
            ),
          ),
        ),
      ),
    ],
  );
}

AppBar previewPlayerViewAppBar({
  required BuildContext context,
  required String filePath,
  required String audioRoute,
  required String mediaType,
}) {
  return AppBar(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(5)),
    ),
    toolbarHeight: 60,
    elevation: 0,
    automaticallyImplyLeading: false,
    leading: SizedBox(
      width: 45,
      height: 45,
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: IconButton(
          splashRadius: 20,
          icon: Image.asset("assets/img/menu/keyboard_arrow_down.png"),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
    ),
    centerTitle: true,
    backgroundColor: TColor.bg,
    title: Text(
      mediaType == "video"
          ? AppLocalizations.of(context)!.video_preview
          : AppLocalizations.of(context)!.song_preview,
      style: TextStyle(
        fontWeight: FontWeight.w900,
        color: TColor.org,
        fontSize: 19,
      ),
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: SizedBox(
            width: 50,
            height: 50,
            child: IconButton(
              splashRadius: 20,
              icon: Image.asset("assets/img/menu/more_horiz.png"),
              onPressed: () async {
                final mediaIsFavorite = await AppDatabase.instance.isFavorite(
                  filePath,
                );

                if (context.mounted) {
                  final result = await showModalBottomSheet<String>(
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    context: context,
                    builder: (BuildContext context) {
                      return PlayerPreviewAppBarActionsBottomSheet(
                        mediaIsFavorite: mediaIsFavorite,
                        fullFilePath: filePath,
                        audioRoute: audioRoute,
                        mediaType: mediaType,
                      );
                    },
                  );
                  if (result == "close_song_preview_bottom_sheet") {
                    if (context.mounted) {
                      Navigator.pop(context, "close_song_preview_bottom_sheet");
                    }
                  } else {
                    // Do not close the Player Preview bottom sheet
                  }
                }
              },
            ),
          ),
        ),
      ),
    ],
  );
}
