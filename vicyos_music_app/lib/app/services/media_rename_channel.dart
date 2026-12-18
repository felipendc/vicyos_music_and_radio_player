import 'package:flutter/services.dart';

class FileRenamerChannel {
  static const MethodChannel _channel = MethodChannel('file_renamer_channel');

  /// Returns:
  /// - true  → if rename succeeded
  /// - false → if rename failed
  static Future<bool> renameFile({
    required String oldPath,
    required String newName,
  }) async {
    if (oldPath.isEmpty || newName.isEmpty) {
      return false;
    }

    try {
      final bool result = await _channel.invokeMethod('renameFile', {
        'oldPath': oldPath,
        'newName': newName,
      });

      return result;
    } catch (e) {
      return false;
    }
  }
}
