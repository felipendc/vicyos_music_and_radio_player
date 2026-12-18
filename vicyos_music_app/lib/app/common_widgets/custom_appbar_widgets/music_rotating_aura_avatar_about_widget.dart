import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/aura_avatar_animations_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/about/bottomsheet_about.dart';

class MusicRotatingAuraAvatarAbout extends StatelessWidget {
  final Size media;
  const MusicRotatingAuraAvatarAbout({
    super.key,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 0, 8, 0),
      child: GestureDetector(
        onTap: () {
          if (deviceTypeIsSmartphone()) {
            // Hide Mini Player
            hideMiniPlayerNotifier(true);
          }

          showModalBottomSheet<void>(
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            context: context,
            builder: (BuildContext context) {
              return const AboutAppBottomSheet();
            },
          ).whenComplete(
            () {
              if (deviceTypeIsSmartphone()) {
                // "When the bottom sheet is closed, send a signal to show the mini player again."
                hideMiniPlayerNotifier(false);
              }
            },
          );
        },
        child: RotatingAuraAvatar(media: media),
      ),
    );
  }
}
