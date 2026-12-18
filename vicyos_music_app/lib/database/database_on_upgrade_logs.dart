import 'package:sqflite/sqflite.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_australia.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_brazil.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_canada.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_united_kingdom.dart';
import 'package:vicyos_music/app/radio_player/radio_stations/radio_stations_list_united_states.dart';

// Setup Radio tables and initial data for version 2
Future<void> setupRadioTablesAndInitialData(Database db) async {
  // ---------------------------------------------
  // 1) Create tables (save for  onCreate and onUpgrade)
  // ---------------------------------------------
  await db.execute(''' 
    CREATE TABLE IF NOT EXISTS radio_stations ( 
      radioStationId TEXT PRIMARY KEY, 
      radioStationCountry TEXT, 
      radioStationName TEXT, 
      radioStationLocation TEXT, 
      radioStationUrl TEXT, 
      radioStationLogo TEXT, 
      radioStationStatus TEXT 
    ) 
  ''');

  await db.execute(''' 
    CREATE TABLE IF NOT EXISTS radio_metadata (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      radio_local_version INTEGER NOT NULL DEFAULT 1,
      upgrading_status TEXT NOT NULL DEFAULT 'none',
      current_manifest_branch TEXT NOT NULL DEFAULT 'main'
    ) 
  ''');

  final batch = db.batch();

  // ---------------------------------------------
  // 2) Ensure metadata (Only once)
  // ---------------------------------------------
  batch.insert('radio_metadata', {
    'id': 1,
    'radio_local_version': 1,
    'upgrading_status': 'none',
    'current_manifest_branch': 'main',
  }, conflictAlgorithm: ConflictAlgorithm.ignore);

  // ---------------------------------------------
  // 3) Insert initial radio stations
  // ---------------------------------------------
  final allRadios = [
    ...radioStationsBrazil,
    ...radioStationsUSA,
    ...radioStationsUK,
    ...radioStationsCanada,
    ...radioStationsAustralia,
  ];

  // Add all radio station to the Database on first start
  for (final radio in allRadios) {
    batch.insert(
      'radio_stations',
      radio.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  await batch.commit(noResult: true);
}

// Use this structure base
// Future<void> version3(Database db) async {
//   // My code will be placed right here!
// }
