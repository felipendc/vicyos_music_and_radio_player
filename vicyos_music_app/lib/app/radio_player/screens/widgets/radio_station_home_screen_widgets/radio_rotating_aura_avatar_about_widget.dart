import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/aura_avatar_animations_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/about/bottomsheet_about.dart';

class RotatingAuraAvatarClickableButton extends StatelessWidget {
  const RotatingAuraAvatarClickableButton({super.key});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.sizeOf(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 0, 8, 0),
      child: GestureDetector(
          onTap: () {
            if (deviceTypeIsSmartphone()) {
              // Show Radio Mini Player
              hideMiniRadioPlayerNotifier(true);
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
                  // Hide radio mini player if it is open
                  hideMiniRadioPlayerNotifier(false);
                }
              },
            );
          },
          child: RotatingAuraAvatar(media: media)),
    );
  }
}
