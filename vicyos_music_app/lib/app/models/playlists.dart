import 'package:vicyos_music/app/models/audio_info.dart';

class Playlists {
  String playlistName;
  List<MediaInfo> playlistMedia;

  Playlists({
    required this.playlistName,
    required this.playlistMedia,
  });

  static Playlists fromMap(Map<String, dynamic> map) {
    return Playlists(
      playlistName: map["playlistName"],
      playlistMedia: (map["playlistSongs"] as List)
          .map((e) => MediaInfo.fromMap(e))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "playlistName": playlistName,
      "playlistSongs": playlistMedia.map((e) => e.toMap()).toList(),
    };
  }
}
