import 'package:flutter/services.dart';

class NativeMediaDelete {
  static const MethodChannel _channel =
      MethodChannel("vicyos/delete_media_uri");

  static Future<bool> deleteAudio(String path) async {
    final result = await _channel.invokeMethod(
      "deleteAudioByPath",
      {"path": path},
    );

    return result == true;
  }
}
