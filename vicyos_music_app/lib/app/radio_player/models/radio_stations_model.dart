import 'package:uuid/uuid.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';

final _uuid = const Uuid();

class RadioStationInfo {
  RadioCountries radioStationCountry;
  String radioStationId;
  String radioStationName;
  String radioStationLocation;
  String radioStationUrl;

  String? radioStationLogo;
  RadioStationConnectionStatus? radioStationStatus;

  RadioStationInfo({
    required this.radioStationCountry,
    required this.radioStationId,
    required this.radioStationName,
    required this.radioStationLocation,
    required this.radioStationUrl,
    this.radioStationLogo,
    this.radioStationStatus,
  });

  static RadioStationInfo fromMap(Map<String, dynamic> map) {
    return RadioStationInfo(
      radioStationCountry: RadioCountries.values.byName(
        map["radioStationCountry"],
      ),
      radioStationId: map["radioStationId"],
      radioStationName: map['radioStationName'],
      radioStationLocation: map['radioStationLocation'],
      radioStationUrl: map['radioStationUrl'],
      radioStationLogo: map['radioStationLogo'],
      radioStationStatus: map['radioStationStatus'] != null
          ? RadioStationConnectionStatus.values.byName(
              map['radioStationStatus'],
            )
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'radioStationId': radioStationId,
      'radioStationCountry': radioStationCountry.name, // enum → string
      'radioStationName': radioStationName,
      'radioStationLocation': radioStationLocation,
      'radioStationUrl': radioStationUrl,
      'radioStationLogo': radioStationLogo,
      'radioStationStatus': radioStationStatus?.name,
    };
  }

  factory RadioStationInfo.fromJson(Map<String, dynamic> json) {
    return RadioStationInfo(
      radioStationId: (json['id'] == null || json['id'].toString().isEmpty)
          ? _uuid.v4()
          : json['id'].toString(),

      radioStationName: json['name'] ?? '',

      radioStationCountry: RadioCountries.values.firstWhere(
        (e) => e.name == json['country'],
        orElse: () => RadioCountries.none,
      ),

      radioStationLocation: json['location'] ?? '',
      radioStationUrl: json['streamUrl'] ?? '',

      radioStationLogo: json['logo'],
      radioStationStatus: null,
    );
  }
}
