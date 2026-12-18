import 'dart:convert';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:http/http.dart' as http;
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';

Future<int> fetchManifestVersion() async {
  final String branchVersion = isRadioStationsInternalTesting
      ? "testing"
      : "main";
  try {
    final url = Uri.parse(
      'https://raw.githubusercontent.com/VicyosMusicPlayerPlugins/vicyos_radio_stations_update_manifest/$branchVersion/radio_station_metadata.json',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      debugPrint('Failed to load file: ${response.statusCode}');
      return 1;
    }

    final data = jsonDecode(response.body);

    return (data['version'] is int)
        ? data['version']
        : int.tryParse(data['version'].toString()) ?? 1;
  } catch (e) {
    debugPrint('Error fetching manifest: $e');
    return 1;
  }
}
