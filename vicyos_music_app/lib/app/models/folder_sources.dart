import 'package:vicyos_music/app/models/audio_info.dart';

class FolderSources {
  String folderName;
  String folderPath;
  int folderSongCount;
  int folderVideoCount;
  List<MediaInfo> mediaPathList;
  String mediaTypeFilter;

  FolderSources({
    required this.folderName,
    required this.folderPath,
    required this.folderSongCount,
    required this.folderVideoCount,
    required this.mediaPathList,
    required this.mediaTypeFilter,
  });

  static FolderSources fromMap(Map<String, dynamic> map) {
    return FolderSources(
      folderName: map["folderName"],
      folderPath: map["folderPath"],
      folderSongCount: map["folderSongCount"],
      folderVideoCount: map["folderVideoCount"] ?? 0,
      mediaPathList: (map["songPathList"] as List)
          .map((e) => MediaInfo.fromMap(e))
          .toList(),
      mediaTypeFilter: map["mediaTypeFilter"],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "folderName": folderName,
      "folderPath": folderPath,
      "folderSongCount": folderSongCount,
      "folderVideoCount": folderVideoCount,
      "songPathList": mediaPathList.map((e) => e.toMap()).toList(),
      "mediaTypeFilter": mediaTypeFilter,
    };
  }
}
