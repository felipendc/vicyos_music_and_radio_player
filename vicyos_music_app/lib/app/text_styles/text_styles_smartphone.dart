import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';

final TextStyle bottomSheetTextStyles = TextStyle(
  fontFamily: "RobotoRegular",
  // fontWeight: FontWeight.w500,
  color: TColor.primaryText80,
  fontSize: 18,
  fontVariations: [FontVariation('wght', 540)],
);

final TextStyle playerPreviewDurationTextStyles = TextStyle(
  color: TColor.secondaryText,
  fontVariations: [FontVariation('wdth', 100), FontVariation('wght', 430)],
  letterSpacing: 0.2,
  fontSize: 15,
);

final TextStyle mainPlayerDurationAndIndexTextStyles = TextStyle(
  color: TColor.secondaryText,
  fontSize: 15,
  fontVariations: [FontVariation('wdth', 100), FontVariation('wght', 410)],
  letterSpacing: 0.2,
);

final TextStyle bottomSheetTextFieldHint = const TextStyle(
  color: Colors.white,
  fontFamily: "RobotoRegular",
  // fontVariations: [FontVariation('wdth', 505)],
);
