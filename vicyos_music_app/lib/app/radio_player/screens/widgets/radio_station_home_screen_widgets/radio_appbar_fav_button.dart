import 'package:material_ui/material_ui.dart';
import 'package:just_audio/just_audio.dart';
import 'package:vicyos_music/app/radio_player/bottomsheet/radio_station_favorites_bottom_sheet/radio_bottom_sheet_favorite_radio_station.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';

class RadioAppbarFavButton extends StatelessWidget {
  const RadioAppbarFavButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 38,
          height: 38,
          child: IconButton(
            splashRadius: 17.3,
            padding: EdgeInsets.zero, // Removes default internal padding
            constraints:
                const BoxConstraints(), // Removes default size constraints
            iconSize: 20,
            onPressed: () async {
              if (IAPService().isPro) {
                // Hide Radio Mini Player
                hideMiniRadioPlayerNotifier(true);

                if (context.mounted) {
                  showModalBottomSheet<void>(
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    context: context,
                    builder: (BuildContext context) {
                      return const RadioBottomSheetFavoriteRadioStation();
                    },
                  ).whenComplete(
                    () {
                      // Show Radio Mini Player again
                      hideMiniRadioPlayerNotifier(false);
                    },
                  );
                }
              } else {
                hideMiniRadioPlayerNotifier(true);
                showModalBottomSheet<void>(
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  context: context,
                  builder: (BuildContext context) {
                    return const BuyProVersionScreen();
                  },
                ).whenComplete(() {
                  hideMiniRadioPlayerNotifier(false);
                });
              }
            },
            icon: Center(
              // Ensures the icon grows from the center
              child: StreamBuilder<RadioRoute>(
                stream: heartBeatEffectStreamController.stream,
                builder: (context, snapshot) {
                  final heartBeatEffect = snapshot.data;

                  if (radioPlayer.processingState == ProcessingState.loading ||
                      radioPlayer.processingState ==
                          ProcessingState.buffering ||
                      radioPlayer.processingState == ProcessingState.idle &&
                          !radioPlayer.playing) {
                    return const Icon(
                      Icons.favorite_border_rounded,
                      size: 24,
                      color: Colors.white70,
                    );
                  }

                  if (heartBeatEffect == RadioRoute.favorites &&
                      currentRadioRoute == RadioRoute.favorites.toString() &&
                      radioPlayer.playing) {
                    return Icon(
                      Icons.favorite_border_rounded,
                      size: favoriteRadioStationHeartbeatEffect.heartSize,
                      color: favoriteRadioStationHeartbeatEffect.heartBeatColor,
                    );
                  }

                  return const Icon(
                    Icons.favorite_border_rounded,
                    size: 24,
                    color: Colors.white70,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
