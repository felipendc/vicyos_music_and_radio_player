import 'dart:io';

import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/models/folder_sources.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/database/database.dart';

List<RadioStationInfo> foundStations = <RadioStationInfo>[];
List<MediaInfo> foundMedia = <MediaInfo>[];

// ========= MUSIC AND VIDEO SEARCH BAR =========

Future<void> searchMediaFilesByName(
    List<FolderSources> folders, String searchTerm) async {
  Set<String> foundFilesPaths = {};
  isSearchingMediaNotifier(Searching.searching);
  // Using a Set to store file paths and avoid duplicates

  foundFilesPaths.clear();
  foundMedia.clear();

  String searchQuery =
      searchTerm.trim().toLowerCase(); // Normalize search query

  for (String folder in folders.map((folder) => folder.folderPath).toList()) {
    Directory dir = Directory(folder);

    if (await dir.exists()) {
      List<FileSystemEntity> files = dir.listSync();

      for (var file in files) {
        if (file is File) {
          String fileName = file.uri.pathSegments.last.toLowerCase();
          // debugPrint("File found: $fileName");

          // Check if the file name contains the search term
          if (fileName.contains(searchQuery)) {
            // Check if the file path has already been added
            if (!foundFilesPaths.contains(file.path)) {
              foundFilesPaths
                  .add(file.path); // Avoid duplicates based on the full path
              // debugPrint("Match found: $fileName");

              try {
                // Gets the path of the matched file and
                // and return it as a MediaModel from the Database
                List<MediaInfo> mediaModel = await AppDatabase.instance
                    .returnMediaPathAsModel(file.path);
                foundMedia.add(
                  mediaModel.first,
                );
              } catch (e) {
                // debugPrint("Error processing file: ${file.path} | Error: $e");
              }
            }
          }
        }
      }
    } else {
      // debugPrint("Directory not found: $folder");
    }
  }

  if (foundMedia.isEmpty) {
    isSearchingMediaNotifier(Searching.nothingFound);
    // debugPrint("No matching files found.");
  } else {
    isSearchingMediaNotifier(Searching.finished);
  }

  // debugPrint("Final found files: ${foundMedia.map((s) => s.name).toList()}");
}

// ================ RADIO SEARCH BAR ================
Future<void> searchRadioStationsByName(
    List<RadioStationInfo> radioStationsList, String searchTerm) async {
  isSearchingMediaNotifier(Searching.searching);
  Set<String> foundStationNames =
      {}; // Using a Set to store station paths and avoid duplicates
  foundStationNames.clear();
  foundStations.clear();

  String searchQuery =
      searchTerm.trim().toLowerCase(); // Normalize search query

  for (RadioStationInfo station in radioStationsList) {
    String stationName = station.radioStationName.toLowerCase();

    // Check if the station name contains the search term
    if (stationName.contains(searchQuery)) {
      // Check if the station name has already been added
      if (!foundStationNames.contains(stationName)) {
        foundStationNames
            .add(stationName); // Avoid duplicates based on the full path

        try {
          foundStations.add(station);
        } catch (e) {
          // debugPrint("Error processing file: ${station.radioName} | Error: $e");
        }
      }
    }
  }

  if (foundStations.isEmpty) {
    isSearchingMediaNotifier(Searching.nothingFound);
  } else {
    isSearchingMediaNotifier(Searching.finished);
  }
}
