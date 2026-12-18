import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/text_related_widgets/slider_value_indicator_shape_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';

StreamBuilder<void> volumeSliderWithoutLabel(BuildContext context) {
  return StreamBuilder<void>(
    stream: systemVolumeStreamController.stream,
    builder: (context, snapshot) {
      return SliderTheme(
        data: SliderTheme.of(context).copyWith(
          showValueIndicator: ShowValueIndicator.alwaysVisible,
          trackHeight: 5,
          trackShape: const RoundedRectSliderTrackShape(),
          activeTrackColor: Colors.purple.shade800,
          inactiveTrackColor: Colors.purple.shade200,
          thumbShape: RoundSliderThumbShape(
            elevation: BorderSide.strokeAlignOutside,
            enabledThumbRadius: 11.0,
            pressedElevation: 0.0,
          ),
          thumbColor: Colors.pinkAccent,
          overlayColor: Colors.pinkAccent,
          overlayShape: RoundSliderOverlayShape(overlayRadius: 11),
          tickMarkShape: const RoundSliderTickMarkShape(),
          activeTickMarkColor: Colors.purple.shade800,
          inactiveTickMarkColor: Colors.purple.shade200,
          valueIndicatorShape: const CircleValueIndicatorShape(),
          valueIndicatorColor: Colors.black,
          valueIndicatorTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 16.0,
          ),
        ),
        child: Slider(
          min: 0.0,
          max: 100.0,
          value: volumeSliderValue,
          divisions: 20,
          label: "",
          onChanged: (value) {
            systemVolumeNotifier();
            setVolume(value);
          },
        ),
      );
    },
  );
}
