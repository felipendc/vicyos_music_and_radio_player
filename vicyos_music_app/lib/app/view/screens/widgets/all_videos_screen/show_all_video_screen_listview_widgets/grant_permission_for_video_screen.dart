import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/permission_handler/permission_handler.dart';
import 'package:vicyos_music/app/view/screens/home_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class GrantPermissionForVideoScreen extends StatelessWidget {
  const GrantPermissionForVideoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 250,
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.only(left: 40, right: 40),
            child: Container(
              color: TColor.bg,
              child: Center(
                child: Text(
                  textAlign: TextAlign.center,
                  AppLocalizations.of(context)!.no_permission_to_acess_video,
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
            var videoStatus = await Permission.videos.status;
            if (!videoStatus.isGranted) {
              videoStatus = await Permission.videos.request();
            }
            isPermissionForVideosGranted = videoStatus.isGranted;
            if (!isPermissionForVideosGranted) {
              appSettingsWasOpened = await openAppSettings();
            }
            initSyncMediaFiles(isFromMediaWatcherListener: false);
          },
        )
      ],
    );
  }
}
