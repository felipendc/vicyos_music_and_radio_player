class MediaInfo {
  String path;
  String name;
  String size;
  String extension;
  String mediaType;
  String duration;
  String? albumArt;
  String? mediaRoute;

  MediaInfo({
    required this.path,
    required this.name,
    required this.size,
    required this.extension,
    required this.mediaType,
    required this.duration,
    this.albumArt,
    this.mediaRoute,
  });

  static MediaInfo fromMap(Map<String, dynamic> map) {
    return MediaInfo(
      path: map['path'],
      name: map['name'],
      size: map['size'],
      extension: map['extension'],
      mediaType: map['mediaType'],
      duration: map['duration'],
      albumArt: map['albumArt'],
      mediaRoute: map['mediaRoute'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "path": path,
      "name": name,
      "size": size,
      "extension": extension,
      "mediaType": mediaType,
      "duration": duration,
      "albumArt": albumArt,
      "mediaRoute": mediaRoute,
    };
  }

  /// COPIES THE OBJECT, CHANGING ONLY THE NECESSARY FIELDS
  MediaInfo copyWith({
    String? path,
    String? name,
    String? size,
    String? extension,
    String? mediaType,
    String? duration,
    String? albumArt,
    String? mediaRoute,
  }) {
    return MediaInfo(
      path: path ?? this.path,
      name: name ?? this.name,
      size: size ?? this.size,
      extension: extension ?? this.extension,
      mediaType: mediaType ?? this.mediaType,
      duration: duration ?? this.duration,
      albumArt: albumArt ?? this.albumArt,
      mediaRoute: mediaRoute ?? this.mediaRoute,
    );
  }
}
