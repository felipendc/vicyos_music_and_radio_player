import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

class RadioLogoImage extends StatelessWidget {
  final String? radioLogo;
  const RadioLogoImage({super.key, required this.radioLogo});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      width: radioLogo != null ? 45 : 32,
      height: radioLogo != null ? 45 : 32,
      (radioLogo == null) ? "assets/img/radio/radio_icon.png" : radioLogo!,
      color: radioLogo != null ? null : TColor.focus,
    );
  }
}
