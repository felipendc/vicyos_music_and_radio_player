import 'package:material_ui/material_ui.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import 'package:wave_progress_widget/wave_progress.dart';

class RadioSleekCircularSlider extends StatelessWidget {
  final Size media;

  const RadioSleekCircularSlider({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(media.width * 0.7),
          child: Image.asset(
            "assets/img/default_album_art/lofi-woman-album-cover-art_10.png",
            width: media.width * 0.6,
            height: media.width * 0.6,
            fit: BoxFit.cover,
          ),
        ),
        WaveProgress(
          size: MediaQuery.of(context).size.width * 0.598,
          borderColor: Colors.transparent,
          fillColor: Colors.blueAccent,
          progress: 9.0,
        ),
        SizedBox(
          width: media.width * 0.6,
          height: media.width * 0.6,
          child: SleekCircularSlider(
            appearance: CircularSliderAppearance(
                customWidths: CustomSliderWidths(
                    trackWidth: 4, progressBarWidth: 6, shadowWidth: 30),
                customColors: CustomSliderColors(
                    dotColor: const Color(0xffFFB1B2),
                    trackColor: const Color(0xffffffff).withValues(alpha: 0.3),
                    progressBarColors: [
                      const Color(0xffFB9967),
                      const Color(0xffE9585A)
                    ],
                    shadowColor: const Color(0xffFFB1B2),
                    shadowMaxOpacity: 0.05),
                infoProperties: InfoProperties(
                  topLabelStyle: const TextStyle(
                      color: Colors.transparent,
                      fontSize: 16,
                      fontWeight: FontWeight.w400),
                  topLabelText: 'Elapsed',
                  bottomLabelStyle: const TextStyle(
                      color: Colors.transparent,
                      fontSize: 16,
                      fontWeight: FontWeight.w400),
                  bottomLabelText: 'time',
                  mainLabelStyle: const TextStyle(
                      color: Colors.transparent,
                      fontSize: 50.0,
                      fontWeight: FontWeight.w600),
                ),
                startAngle: 270,
                angleRange: 360,
                size: 350.0),
            min: 0,
            max: 100,

            // The initValue.
            initialValue: 0,
            onChange: null,
          ),
        ),
      ],
    );
  }
}
