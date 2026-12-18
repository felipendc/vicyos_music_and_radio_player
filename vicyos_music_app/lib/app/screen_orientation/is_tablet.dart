import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';

void setDeviceType(BuildContext context) {
  final size = MediaQuery.of(context).size;
  final largestDimension = max(size.width, size.height);

  if (largestDimension > 1100) {
    deviceType = DeviceType.tablet;
  } else {
    deviceType = DeviceType.smartphone;
  }
}
