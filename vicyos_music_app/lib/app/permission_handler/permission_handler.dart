// import 'dart:io';
//
// import 'package:flutter/foundation.dart';
// import 'package:permission_handler/permission_handler.dart';

//
// Future<void> requestAudioPermission() async {
//   if (kIsWeb) {
//     isPermissionGranted = true;
//     return;
//   }
//
//   if (!Platform.isAndroid) {
//     // iOS fallback
//     var status = await Permission.storage.status;
//     if (!status.isGranted) {
//       status = await Permission.storage.request();
//     }
//     isPermissionGranted = status.isGranted;
//     return;
//   }
//
//   int sdkInt = await _getAndroidSdkInt();
//
//   if (sdkInt >= 33) {
//     // Android 13+ (Tiramisu)
//     // READ_MEDIA_AUDIO covers audio
//     // READ_MEDIA_VIDEO covers videos
//     var audioStatus = await Permission.audio.status;
//     if (!audioStatus.isGranted) {
//       audioStatus = await Permission.audio.request();
//     }
//
//     var videoStatus = await Permission.videos.status;
//     if (!videoStatus.isGranted) {
//       videoStatus = await Permission.videos.request();
//     }
//
//     isPermissionGranted = audioStatus.isGranted || videoStatus.isGranted;
//   } else {
//     // Android 12 and below
//     var storageStatus = await Permission.storage.status;
//     if (!storageStatus.isGranted) {
//       storageStatus = await Permission.storage.request();
//     }
//     isPermissionGranted = storageStatus.isGranted;
//   }
//
//   debugPrint("Audio/Video permission granted: $isPermissionGranted");
//
//   var audioStatus = await Permission.audio.status;
//
//   if (audioStatus.isGranted) {
//     isPermissionGranted = true;
//   } else {
//     isPermissionGranted = false;
//   }
// }
//
// // Function to get Android SDK version
// Future<int> _getAndroidSdkInt() async {
//   try {
//     final result = await Process.run('getprop', ['ro.build.version.sdk']);
//     if (result.exitCode == 0) {
//       return int.tryParse(result.stdout.toString().trim()) ?? 0;
//     }
//   } catch (e) {
//     debugPrint("Error getting Android SDK: $e");
//   }
//   return 0;
// }

// ----------- Temporary Backup ----------

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

bool isPermissionGranted = false;
bool isPermissionForVideosGranted = false;
// String internalStorage = '/storage/emulated/0/Music/';

Future<void> requestAudioPermission() async {
  if (kIsWeb) {
    isPermissionGranted = true;
    return;
  }

  Permission permission;
  int sdkInt = 0;
  if (Platform.isAndroid) {
    sdkInt = await _getAndroidSdkInt();
  }

  if (Platform.isAndroid && sdkInt >= 33) {
    // Android 13+
    var audioStatus = await Permission.audio.status;
    if (!audioStatus.isGranted) audioStatus = await Permission.audio.request();

    var videoStatus = await Permission.videos.status;
    if (!videoStatus.isGranted) videoStatus = await Permission.videos.request();

    isPermissionGranted = audioStatus.isGranted;
    isPermissionForVideosGranted = videoStatus.isGranted;
  } else {
    // Android 12 and below or iOS
    permission = Platform.isAndroid ? Permission.storage : Permission.storage;

    var status = await permission.status;
    if (!status.isGranted) {
      status = await permission.request();
    }
    isPermissionGranted = status.isGranted;
  }

  // debugPrint("Audio/Video permission granted: $isPermissionGranted");
}

// Function to get Android SDK version
Future<int> _getAndroidSdkInt() async {
  try {
    final result = await Process.run('getprop', ['ro.build.version.sdk']);
    if (result.exitCode == 0) {
      return int.tryParse(result.stdout.toString().trim()) ?? 0;
    }
  } catch (e) {
    // debugPrint("Error getting Android SDK: $e");
  }
  return 0;
}
