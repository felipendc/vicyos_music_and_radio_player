import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
    Locale('pt', 'BR')
  ];

  /// No description provided for @vicyos_radio.
  ///
  /// In en, this message translates to:
  /// **'Vicyos Radio'**
  String get vicyos_radio;

  /// No description provided for @vicyos_music_pro.
  ///
  /// In en, this message translates to:
  /// **'Vicyos Music Pro'**
  String get vicyos_music_pro;

  /// No description provided for @vicyos_music.
  ///
  /// In en, this message translates to:
  /// **'Vicyos Music'**
  String get vicyos_music;

  /// No description provided for @welcome_to.
  ///
  /// In en, this message translates to:
  /// **'Welcome to...'**
  String get welcome_to;

  /// No description provided for @just_a_sec.
  ///
  /// In en, this message translates to:
  /// **'Just a sec...'**
  String get just_a_sec;

  /// No description provided for @no_search_results.
  ///
  /// In en, this message translates to:
  /// **'No search results'**
  String get no_search_results;

  /// No description provided for @streaming_all_capitalized.
  ///
  /// In en, this message translates to:
  /// **'STREAMING'**
  String get streaming_all_capitalized;

  /// No description provided for @prepositionOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get prepositionOf;

  /// No description provided for @the_radio_is_turned_off.
  ///
  /// In en, this message translates to:
  /// **'The radio is turned off'**
  String get the_radio_is_turned_off;

  /// No description provided for @ellipsis.
  ///
  /// In en, this message translates to:
  /// **'...'**
  String get ellipsis;

  /// No description provided for @folder_name.
  ///
  /// In en, this message translates to:
  /// **'Folder:'**
  String get folder_name;

  /// No description provided for @play_all_the_songs_from_this_folder.
  ///
  /// In en, this message translates to:
  /// **'Play all'**
  String get play_all_the_songs_from_this_folder;

  /// No description provided for @playing_all_the_songs_from_this_folder.
  ///
  /// In en, this message translates to:
  /// **'Playing all the songs from this folder'**
  String get playing_all_the_songs_from_this_folder;

  /// No description provided for @add_songs.
  ///
  /// In en, this message translates to:
  /// **'Add songs'**
  String get add_songs;

  /// No description provided for @song_name.
  ///
  /// In en, this message translates to:
  /// **'Song name:'**
  String get song_name;

  /// No description provided for @video_name.
  ///
  /// In en, this message translates to:
  /// **'Video name:'**
  String get video_name;

  /// No description provided for @add_to_play_next.
  ///
  /// In en, this message translates to:
  /// **'Add to Play Next'**
  String get add_to_play_next;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @delete_from_device.
  ///
  /// In en, this message translates to:
  /// **'Delete from device'**
  String get delete_from_device;

  /// No description provided for @clear_queue_all_capitalized.
  ///
  /// In en, this message translates to:
  /// **'CLEAR QUEUE'**
  String get clear_queue_all_capitalized;

  /// No description provided for @song_preview.
  ///
  /// In en, this message translates to:
  /// **'Song Preview'**
  String get song_preview;

  /// No description provided for @video_preview.
  ///
  /// In en, this message translates to:
  /// **'Vídeo Preview'**
  String get video_preview;

  /// No description provided for @playback_speed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed:'**
  String get playback_speed;

  /// No description provided for @choose_a_speed.
  ///
  /// In en, this message translates to:
  /// **'Choose a speed'**
  String get choose_a_speed;

  /// No description provided for @default_playback_speed.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get default_playback_speed;

  /// No description provided for @delete_from_device_all_capitalized.
  ///
  /// In en, this message translates to:
  /// **'DELETE FILE FROM DEVICE'**
  String get delete_from_device_all_capitalized;

  /// No description provided for @are_you_sure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get are_you_sure;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @search_with_ellipsis.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search_with_ellipsis;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @radio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get radio;

  /// No description provided for @error_to_play_radio_station_all_capitalized.
  ///
  /// In en, this message translates to:
  /// **'Error to play radio station'**
  String get error_to_play_radio_station_all_capitalized;

  /// No description provided for @the_song_folder_will_be_displayed_here.
  ///
  /// In en, this message translates to:
  /// **'The song folder will be displayed here...'**
  String get the_song_folder_will_be_displayed_here;

  /// No description provided for @unknown_album.
  ///
  /// In en, this message translates to:
  /// **'Unknown Album'**
  String get unknown_album;

  /// No description provided for @the_queue_is_empty.
  ///
  /// In en, this message translates to:
  /// **'The queue is empty'**
  String get the_queue_is_empty;

  /// No description provided for @unknown_artist.
  ///
  /// In en, this message translates to:
  /// **'Unknown Artist'**
  String get unknown_artist;

  /// No description provided for @added_to_queue.
  ///
  /// In en, this message translates to:
  /// **'Added to queue'**
  String get added_to_queue;

  /// No description provided for @added_to_play_next.
  ///
  /// In en, this message translates to:
  /// **'Added to play next'**
  String get added_to_play_next;

  /// No description provided for @repeat_mode_all_capitalized.
  ///
  /// In en, this message translates to:
  /// **'REPEAT MODE:'**
  String get repeat_mode_all_capitalized;

  /// No description provided for @repeating_one.
  ///
  /// In en, this message translates to:
  /// **'Repeating one'**
  String get repeating_one;

  /// No description provided for @playback_is_shuffled.
  ///
  /// In en, this message translates to:
  /// **'Playback is shuffled'**
  String get playback_is_shuffled;

  /// No description provided for @repeating_off.
  ///
  /// In en, this message translates to:
  /// **'Repeating off'**
  String get repeating_off;

  /// No description provided for @repeating_all.
  ///
  /// In en, this message translates to:
  /// **'Repeating all'**
  String get repeating_all;

  /// No description provided for @no_media_files_have_been_found.
  ///
  /// In en, this message translates to:
  /// **'No media files have been found in your device.'**
  String get no_media_files_have_been_found;

  /// No description provided for @there_is_no_music_folder_on_your_device.
  ///
  /// In en, this message translates to:
  /// **'There is no music folder on your device.'**
  String get there_is_no_music_folder_on_your_device;

  /// No description provided for @no_media_permission_has_been_granted.
  ///
  /// In en, this message translates to:
  /// **'No permission to access\nmedia files has been granted.'**
  String get no_media_permission_has_been_granted;

  /// No description provided for @no_permission_to_acess_video.
  ///
  /// In en, this message translates to:
  /// **'Permission to access video files has not been granted.'**
  String get no_permission_to_acess_video;

  /// No description provided for @grant_permission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grant_permission;

  /// No description provided for @deleted_successfully.
  ///
  /// In en, this message translates to:
  /// **'Deleted successfully'**
  String get deleted_successfully;

  /// No description provided for @removed_from_the_queue.
  ///
  /// In en, this message translates to:
  /// **'Removed from queue!'**
  String get removed_from_the_queue;

  /// No description provided for @single_shared_file.
  ///
  /// In en, this message translates to:
  /// **'This file was shared via the Vicyos Music app.'**
  String get single_shared_file;

  /// No description provided for @songs.
  ///
  /// In en, this message translates to:
  /// **'Songs'**
  String get songs;

  /// No description provided for @videos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videos;

  /// No description provided for @all_songs.
  ///
  /// In en, this message translates to:
  /// **'All Songs'**
  String get all_songs;

  /// No description provided for @all_videos.
  ///
  /// In en, this message translates to:
  /// **'All Videos'**
  String get all_videos;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @playlists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get playlists;

  /// No description provided for @add_to_favorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get add_to_favorites;

  /// No description provided for @remove_from_favorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get remove_from_favorites;

  /// No description provided for @delete_a_playlist.
  ///
  /// In en, this message translates to:
  /// **'Delete a playlist'**
  String get delete_a_playlist;

  /// No description provided for @what_to_do.
  ///
  /// In en, this message translates to:
  /// **'What to do?'**
  String get what_to_do;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @this_name_has_already_been_used.
  ///
  /// In en, this message translates to:
  /// **'This name is already in use'**
  String get this_name_has_already_been_used;

  /// No description provided for @please_try_another_one.
  ///
  /// In en, this message translates to:
  /// **'Please try another one'**
  String get please_try_another_one;

  /// No description provided for @create_a_playlist_text_field_hint.
  ///
  /// In en, this message translates to:
  /// **'Example: The best ones...'**
  String get create_a_playlist_text_field_hint;

  /// No description provided for @new_playlist.
  ///
  /// In en, this message translates to:
  /// **'New playlist'**
  String get new_playlist;

  /// No description provided for @choose_a_name.
  ///
  /// In en, this message translates to:
  /// **'Choose a name:'**
  String get choose_a_name;

  /// No description provided for @choose_a_playlist.
  ///
  /// In en, this message translates to:
  /// **'Choose a playlist'**
  String get choose_a_playlist;

  /// No description provided for @playlist_deleted_successfully.
  ///
  /// In en, this message translates to:
  /// **'Playlist deleted successfully!'**
  String get playlist_deleted_successfully;

  /// No description provided for @playlist_created_successfully.
  ///
  /// In en, this message translates to:
  /// **'Playlist created successfully!'**
  String get playlist_created_successfully;

  /// No description provided for @playlist.
  ///
  /// In en, this message translates to:
  /// **'Playlist'**
  String get playlist;

  /// No description provided for @rename_this_playlist.
  ///
  /// In en, this message translates to:
  /// **'Rename this playlist'**
  String get rename_this_playlist;

  /// No description provided for @delete_this_playlist.
  ///
  /// In en, this message translates to:
  /// **'Delete this playlist'**
  String get delete_this_playlist;

  /// No description provided for @rename_playlist.
  ///
  /// In en, this message translates to:
  /// **'Rename playlist'**
  String get rename_playlist;

  /// No description provided for @choose_a_new_name.
  ///
  /// In en, this message translates to:
  /// **'Choose a new name:'**
  String get choose_a_new_name;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @playlist_renamed_successfully.
  ///
  /// In en, this message translates to:
  /// **'Renamed successfully!'**
  String get playlist_renamed_successfully;

  /// No description provided for @add_to_a_playlist.
  ///
  /// In en, this message translates to:
  /// **'Add to a playlist'**
  String get add_to_a_playlist;

  /// No description provided for @added_successfully.
  ///
  /// In en, this message translates to:
  /// **'Added successfully'**
  String get added_successfully;

  /// No description provided for @create_a_new_playlist.
  ///
  /// In en, this message translates to:
  /// **'Create a new playlist'**
  String get create_a_new_playlist;

  /// No description provided for @remove_from_this_playlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from this playlist'**
  String get remove_from_this_playlist;

  /// No description provided for @multiple_selection.
  ///
  /// In en, this message translates to:
  /// **'Multiple selection'**
  String get multiple_selection;

  /// No description provided for @select_files.
  ///
  /// In en, this message translates to:
  /// **'Select songs:'**
  String get select_files;

  /// No description provided for @zero_songs_selected.
  ///
  /// In en, this message translates to:
  /// **'0 songs selected'**
  String get zero_songs_selected;

  /// No description provided for @select_something_first.
  ///
  /// In en, this message translates to:
  /// **'Select something first'**
  String get select_something_first;

  /// No description provided for @choose_an_option.
  ///
  /// In en, this message translates to:
  /// **'Chose an option:'**
  String get choose_an_option;

  /// No description provided for @reorder_songs.
  ///
  /// In en, this message translates to:
  /// **'Reorder songs'**
  String get reorder_songs;

  /// No description provided for @add_to_queue_all_capitalized.
  ///
  /// In en, this message translates to:
  /// **'ADD TO QUEUE'**
  String get add_to_queue_all_capitalized;

  /// No description provided for @add_to_queue.
  ///
  /// In en, this message translates to:
  /// **'Add to queue'**
  String get add_to_queue;

  /// No description provided for @removed_from_favorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removed_from_favorites;

  /// No description provided for @removed_from_this_playlist.
  ///
  /// In en, this message translates to:
  /// **'Removed from this playlist'**
  String get removed_from_this_playlist;

  /// No description provided for @added_to_favorites.
  ///
  /// In en, this message translates to:
  /// **'Added to favorites'**
  String get added_to_favorites;

  /// No description provided for @created_and_song_added_successfully.
  ///
  /// In en, this message translates to:
  /// **'Created and song added successfully!'**
  String get created_and_song_added_successfully;

  /// No description provided for @radio_stream_recording_in_progress.
  ///
  /// In en, this message translates to:
  /// **'Radio stream recording in progress'**
  String get radio_stream_recording_in_progress;

  /// No description provided for @stop_the_radio_stream_first.
  ///
  /// In en, this message translates to:
  /// **'Stop recording first'**
  String get stop_the_radio_stream_first;

  /// No description provided for @radio_recording.
  ///
  /// In en, this message translates to:
  /// **'Radio stream recording'**
  String get radio_recording;

  /// No description provided for @radio_recording_saved_successfully.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully!'**
  String get radio_recording_saved_successfully;

  /// No description provided for @finishing_audio_conversion.
  ///
  /// In en, this message translates to:
  /// **'Finishing audio conversion'**
  String get finishing_audio_conversion;

  /// No description provided for @this_folder_will_be_updated_soon.
  ///
  /// In en, this message translates to:
  /// **'This folder will be updated soon'**
  String get this_folder_will_be_updated_soon;

  /// No description provided for @time_to_sleep.
  ///
  /// In en, this message translates to:
  /// **'It\'s time to sleep...'**
  String get time_to_sleep;

  /// No description provided for @stop_player_in.
  ///
  /// In en, this message translates to:
  /// **'Stop playback in...'**
  String get stop_player_in;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @set_a_timer.
  ///
  /// In en, this message translates to:
  /// **'Set a timer:'**
  String get set_a_timer;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @privacy_policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy_policy;

  /// No description provided for @acknowledgments.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgments'**
  String get acknowledgments;

  /// No description provided for @thanks_to_everyone.
  ///
  /// In en, this message translates to:
  /// **'Thanks to everyone...'**
  String get thanks_to_everyone;

  /// No description provided for @dark_theme_is_based_on.
  ///
  /// In en, this message translates to:
  /// **'Dark UI theme is based on: '**
  String get dark_theme_is_based_on;

  /// No description provided for @special_thanks_to_the.
  ///
  /// In en, this message translates to:
  /// **'Special thanks to the '**
  String get special_thanks_to_the;

  /// No description provided for @for_their_amazing_work_and_support.
  ///
  /// In en, this message translates to:
  /// **'for their amazing work and support.'**
  String get for_their_amazing_work_and_support;

  /// No description provided for @the_icons_in_this_app_were_sourced_from.
  ///
  /// In en, this message translates to:
  /// **'The icons in this app were sourced from: '**
  String get the_icons_in_this_app_were_sourced_from;

  /// No description provided for @the_volume_slider_theme_was_inspired_by.
  ///
  /// In en, this message translates to:
  /// **'The volume slider theme was inspired by: '**
  String get the_volume_slider_theme_was_inspired_by;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @and_with_comma.
  ///
  /// In en, this message translates to:
  /// **', and'**
  String get and_with_comma;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @unable_to_load_version.
  ///
  /// In en, this message translates to:
  /// **'Unable to load version...'**
  String get unable_to_load_version;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version:'**
  String get version;

  /// No description provided for @information_and.
  ///
  /// In en, this message translates to:
  /// **'Information and...'**
  String get information_and;

  /// No description provided for @app_features.
  ///
  /// In en, this message translates to:
  /// **'App features'**
  String get app_features;

  /// No description provided for @information_and_features.
  ///
  /// In en, this message translates to:
  /// **'Information and Features'**
  String get information_and_features;

  /// No description provided for @vicyos_inf_title.
  ///
  /// In en, this message translates to:
  /// **'Vicyos Music App:'**
  String get vicyos_inf_title;

  /// No description provided for @vicyos_inf.
  ///
  /// In en, this message translates to:
  /// **'A Flutter application that allows users to play audio files from local storage and listen to radio streaming.'**
  String get vicyos_inf;

  /// No description provided for @motivation_title_p1.
  ///
  /// In en, this message translates to:
  /// **'What motivated me to create the '**
  String get motivation_title_p1;

  /// No description provided for @motivation_title_p2.
  ///
  /// In en, this message translates to:
  /// **'Vicyos Music app?'**
  String get motivation_title_p2;

  /// No description provided for @motivation_1.
  ///
  /// In en, this message translates to:
  /// **'The main reason I decided to create the Vicyos Music app was my need for a Playback Speed feature with a step size of 0.1x instead of the 0.5x found in most apps.'**
  String get motivation_1;

  /// No description provided for @motivation_2.
  ///
  /// In en, this message translates to:
  /// **'As I\'m learning English, having a Playback Speed with a step size of 0.1x allows me to slow down some podcasts more precisely for practicing English listening.'**
  String get motivation_2;

  /// No description provided for @free_features_title.
  ///
  /// In en, this message translates to:
  /// **'Features available in the free version:'**
  String get free_features_title;

  /// No description provided for @free_features_1.
  ///
  /// In en, this message translates to:
  /// **'Minimalistic and intuitive user interface.'**
  String get free_features_1;

  /// No description provided for @free_features_2.
  ///
  /// In en, this message translates to:
  /// **'Display all folders containing video and audio files in your device.'**
  String get free_features_2;

  /// No description provided for @free_features_3.
  ///
  /// In en, this message translates to:
  /// **'Animations to enhance the user experience.'**
  String get free_features_3;

  /// No description provided for @free_features_4.
  ///
  /// In en, this message translates to:
  /// **'Play songs or folders, or add songs or folders to the current playback queue.'**
  String get free_features_4;

  /// No description provided for @free_features_5.
  ///
  /// In en, this message translates to:
  /// **'Playback controls (play, pause, skip, rewind, volume, seek).'**
  String get free_features_5;

  /// No description provided for @free_features_6.
  ///
  /// In en, this message translates to:
  /// **'Search, delete, share, preview songs, and more...'**
  String get free_features_6;

  /// No description provided for @free_features_7.
  ///
  /// In en, this message translates to:
  /// **'Preview a song while listening to a radio station or another song.'**
  String get free_features_7;

  /// No description provided for @free_features_8.
  ///
  /// In en, this message translates to:
  /// **'Preview songs on the multi-selection screen.'**
  String get free_features_8;

  /// No description provided for @free_features_9.
  ///
  /// In en, this message translates to:
  /// **'Control the playback speed of music or radio stations (great for improving your English listening skills).'**
  String get free_features_9;

  /// No description provided for @free_features_10.
  ///
  /// In en, this message translates to:
  /// **'Add and remove songs from favorites, with the option to reorder them in the favorites screen.'**
  String get free_features_10;

  /// No description provided for @free_features_11.
  ///
  /// In en, this message translates to:
  /// **'Manage your playlists: create, rename, and delete playlists.'**
  String get free_features_11;

  /// No description provided for @free_features_12.
  ///
  /// In en, this message translates to:
  /// **'Choose the repeat mode: shuffle playback, repeat one, repeat all, or turn off repeat for the playback queue.'**
  String get free_features_12;

  /// No description provided for @free_features_13.
  ///
  /// In en, this message translates to:
  /// **'See on the home screen, through an aurora borealis-style indicator bar, the source of the currently playing track.'**
  String get free_features_13;

  /// No description provided for @free_features_14.
  ///
  /// In en, this message translates to:
  /// **'The folder icon of the currently playing track is animated.'**
  String get free_features_14;

  /// No description provided for @free_features_15.
  ///
  /// In en, this message translates to:
  /// **'The icon of the currently playing track is animated.'**
  String get free_features_15;

  /// No description provided for @free_features_16.
  ///
  /// In en, this message translates to:
  /// **'Floating mini player in the app for easy playback control.'**
  String get free_features_16;

  /// No description provided for @free_features_17.
  ///
  /// In en, this message translates to:
  /// **'View the name, size, format, and duration of audio files in music folders and the playback queue.'**
  String get free_features_17;

  /// No description provided for @free_features_18.
  ///
  /// In en, this message translates to:
  /// **'Play music in the background, even with the screen turned off.'**
  String get free_features_18;

  /// No description provided for @free_features_19.
  ///
  /// In en, this message translates to:
  /// **'Control your music from the lock screen.'**
  String get free_features_19;

  /// No description provided for @free_features_20.
  ///
  /// In en, this message translates to:
  /// **'When adding, removing, or editing audio files in the music folder, the app automatically rescans the \"/storage/emulated/0/Music/\" directory and updates the database after a few seconds.'**
  String get free_features_20;

  /// No description provided for @free_features_21.
  ///
  /// In en, this message translates to:
  /// **'Manually rescan the music folder by tapping the sync icon button on the home screen.'**
  String get free_features_21;

  /// No description provided for @free_features_22.
  ///
  /// In en, this message translates to:
  /// **'When the \"Sleep Timer\" is active, the icon displays the remaining time until the player is paused or the radio is turned off, both on the music player screen and the radio player screen.'**
  String get free_features_22;

  /// No description provided for @free_features_23.
  ///
  /// In en, this message translates to:
  /// **'Supported audio and video formats: \nMP3, M4A, OGG, WAV, AAC, MIDI, FLAC, MP4, MKV, and more.\nVideo files are played as audio only, ideal for video podcasts.'**
  String get free_features_23;

  /// No description provided for @free_features_24.
  ///
  /// In en, this message translates to:
  /// **'Blocklist: add or remove audio files, videos, and folders from the blocklist.'**
  String get free_features_24;

  /// No description provided for @free_features_25.
  ///
  /// In en, this message translates to:
  /// **'Rename your music and video files quickly and easily.'**
  String get free_features_25;

  /// No description provided for @pro_features_title.
  ///
  /// In en, this message translates to:
  /// **'Features available in the Pro version:'**
  String get pro_features_title;

  /// No description provided for @pro_features_1.
  ///
  /// In en, this message translates to:
  /// **'Radio stations: A selection of national and international radio stations in Portuguese and English.'**
  String get pro_features_1;

  /// No description provided for @pro_features_2.
  ///
  /// In en, this message translates to:
  /// **'Radio stream recording. Great for improving your English listening skills or identifying your favorite songs.'**
  String get pro_features_2;

  /// No description provided for @pro_features_3.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer: Turn off the radio or stop music or playlist playback after a user-defined time.'**
  String get pro_features_3;

  /// No description provided for @pro_features_4.
  ///
  /// In en, this message translates to:
  /// **'During radio recording, the recording icon shows the elapsed time in real time on the player screen.'**
  String get pro_features_4;

  /// No description provided for @pro_features_5.
  ///
  /// In en, this message translates to:
  /// **'When the radio is on, the radio icon on the home screen becomes animated.'**
  String get pro_features_5;

  /// No description provided for @pro_features_6.
  ///
  /// In en, this message translates to:
  /// **'When the radio is on, the radio icon in the floating mini player is also animated.'**
  String get pro_features_6;

  /// No description provided for @pro_features_7.
  ///
  /// In en, this message translates to:
  /// **'When the radio is playing and a signal is available, the station antenna icon turns green and the radio icon is animated.'**
  String get pro_features_7;

  /// No description provided for @pro_features_8.
  ///
  /// In en, this message translates to:
  /// **'When the radio is offline (no signal), the icon turns orange with a diagonal slash, and the radio is automatically turned off.'**
  String get pro_features_8;

  /// No description provided for @pro_features_9.
  ///
  /// In en, this message translates to:
  /// **'During radio recording, the playback speed is automatically set to 1.0x and can only be changed again after the recording is finished.'**
  String get pro_features_9;

  /// No description provided for @pro_features_10.
  ///
  /// In en, this message translates to:
  /// **'When pausing the radio during recording, the recording is automatically stopped.'**
  String get pro_features_10;

  /// No description provided for @pro_features_11.
  ///
  /// In en, this message translates to:
  /// **'After finishing a radio recording, when accessing the \"Vicyos Radio Recordings\" folder, if the file is still being converted, the user will be notified with a message indicating that there are still files being processed and that the folder will be updated after the conversion is complete.'**
  String get pro_features_11;

  /// No description provided for @pro_features_12.
  ///
  /// In en, this message translates to:
  /// **'When the radio is playing, the current station icon is animated.'**
  String get pro_features_12;

  /// No description provided for @pro_features_13.
  ///
  /// In en, this message translates to:
  /// **'When the radio is paused, the current station icon is animated more slowly and smoothly.'**
  String get pro_features_13;

  /// No description provided for @pro_features_14.
  ///
  /// In en, this message translates to:
  /// **'When a radio station is loading, the signal icon is animated.'**
  String get pro_features_14;

  /// No description provided for @pro_features_15.
  ///
  /// In en, this message translates to:
  /// **'When the radio is turned on or off, the power button changes color: red indicates it is off and green indicates it is on.'**
  String get pro_features_15;

  /// No description provided for @pro_features_16.
  ///
  /// In en, this message translates to:
  /// **'Add and remove radio stations from favorites, with the option to reorder them in the favorites radio station screen.'**
  String get pro_features_16;

  /// No description provided for @terms_of_service.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get terms_of_service;

  /// No description provided for @open_source_licenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get open_source_licenses;

  /// No description provided for @third_party_packages.
  ///
  /// In en, this message translates to:
  /// **'Third-party packages:'**
  String get third_party_packages;

  /// No description provided for @add_to_blocklist.
  ///
  /// In en, this message translates to:
  /// **'Add to blocklist'**
  String get add_to_blocklist;

  /// No description provided for @show_blocklist.
  ///
  /// In en, this message translates to:
  /// **'Show blocklist'**
  String get show_blocklist;

  /// No description provided for @spacial_thanks_to_third_party_pkg_devs.
  ///
  /// In en, this message translates to:
  /// **'I also want to thank the developers of the third-party packages for their excellent work.\n\nThis project wouldn\'t be possible without you.'**
  String get spacial_thanks_to_third_party_pkg_devs;

  /// No description provided for @added_to_blocklist.
  ///
  /// In en, this message translates to:
  /// **'Added to blocklist'**
  String get added_to_blocklist;

  /// No description provided for @removed_from_the_blocklist.
  ///
  /// In en, this message translates to:
  /// **'Removed from the blocklist'**
  String get removed_from_the_blocklist;

  /// No description provided for @unblock_all.
  ///
  /// In en, this message translates to:
  /// **'Unblock all'**
  String get unblock_all;

  /// No description provided for @all_the_folders_are_in_the_blocklist.
  ///
  /// In en, this message translates to:
  /// **'All the folder are in the blocklist'**
  String get all_the_folders_are_in_the_blocklist;

  /// No description provided for @rename_video_elipsis.
  ///
  /// In en, this message translates to:
  /// **'Rename video...'**
  String get rename_video_elipsis;

  /// No description provided for @rename_song_elipsis.
  ///
  /// In en, this message translates to:
  /// **'Rename song...'**
  String get rename_song_elipsis;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @song_renamed_successfully.
  ///
  /// In en, this message translates to:
  /// **'Song renamed successfully!'**
  String get song_renamed_successfully;

  /// No description provided for @video_renamed_successfully.
  ///
  /// In en, this message translates to:
  /// **'Video renamed successfully!'**
  String get video_renamed_successfully;

  /// No description provided for @failed_to_rename.
  ///
  /// In en, this message translates to:
  /// **'Failed to rename…'**
  String get failed_to_rename;

  /// No description provided for @unable_to_rename_video.
  ///
  /// In en, this message translates to:
  /// **'Unable to rename the video'**
  String get unable_to_rename_video;

  /// No description provided for @unable_to_rename_song.
  ///
  /// In en, this message translates to:
  /// **'Unable to rename the song'**
  String get unable_to_rename_song;

  /// No description provided for @purchase_details_title.
  ///
  /// In en, this message translates to:
  /// **'Purchase Details:'**
  String get purchase_details_title;

  /// No description provided for @purchase_details_1.
  ///
  /// In en, this message translates to:
  /// **'Plan type: lifetime, one-time purchase, no subscriptions.'**
  String get purchase_details_1;

  /// No description provided for @purchase_details_2.
  ///
  /// In en, this message translates to:
  /// **'Price: \$2.99 \nFinal price may vary based on your location, taxes, and currency.'**
  String get purchase_details_2;

  /// No description provided for @restore_purchase_title.
  ///
  /// In en, this message translates to:
  /// **'If you have already purchased the Pro version:'**
  String get restore_purchase_title;

  /// No description provided for @restore_purchase_1.
  ///
  /// In en, this message translates to:
  /// **'Tap the \"Restore\" button.\n\nIf it doesn’t work...\n\n1) Uninstall the app.\n2) Open the Play Store.\n3) Tap your profile picture.\n4) Tap: Switch account.\n5) Select the Google (Gmail) account used to purchase the Pro version.\n6) If you’re not sure, also check the Google (Gmail) account linked to your credit card or used for the payment.\n7) Download the Vicyos Music app again.\n8) Open the Vicyos Music app.\n9) Tap \"Restore\".'**
  String get restore_purchase_1;

  /// No description provided for @unlock_pro_version.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pro Version'**
  String get unlock_pro_version;

  /// No description provided for @restore_pro_version.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore_pro_version;

  /// No description provided for @extra_features.
  ///
  /// In en, this message translates to:
  /// **'Extra features'**
  String get extra_features;

  /// No description provided for @purchase_status.
  ///
  /// In en, this message translates to:
  /// **'Purchase status:'**
  String get purchase_status;

  /// No description provided for @purchase_completed_successfully.
  ///
  /// In en, this message translates to:
  /// **'Your purchase was completed successfully!'**
  String get purchase_completed_successfully;

  /// No description provided for @purchase_restored.
  ///
  /// In en, this message translates to:
  /// **'Your purchase has been restored successfully!'**
  String get purchase_restored;

  /// No description provided for @country_name_brazil.
  ///
  /// In en, this message translates to:
  /// **'Brazil'**
  String get country_name_brazil;

  /// No description provided for @country_name_united_states.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get country_name_united_states;

  /// No description provided for @country_name_united_kingdom.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get country_name_united_kingdom;

  /// No description provided for @country_name_canada.
  ///
  /// In en, this message translates to:
  /// **'Canada'**
  String get country_name_canada;

  /// No description provided for @country_name_australia.
  ///
  /// In en, this message translates to:
  /// **'Australia'**
  String get country_name_australia;

  /// No description provided for @you_are_not_connected.
  ///
  /// In en, this message translates to:
  /// **'You\'re not connected'**
  String get you_are_not_connected;

  /// No description provided for @try_checking_your_internet.
  ///
  /// In en, this message translates to:
  /// **'Try checking your internet'**
  String get try_checking_your_internet;

  /// No description provided for @favorite_radio_station_title.
  ///
  /// In en, this message translates to:
  /// **'Favorite Stations:'**
  String get favorite_radio_station_title;

  /// No description provided for @recording_will_start_after_conversion.
  ///
  /// In en, this message translates to:
  /// **'Recording will start after the conversion....'**
  String get recording_will_start_after_conversion;

  /// No description provided for @radio_station_new_update_title.
  ///
  /// In en, this message translates to:
  /// **'NEW UPDATE'**
  String get radio_station_new_update_title;

  /// No description provided for @radio_station_new_update_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Updating radio stations...'**
  String get radio_station_new_update_subtitle;

  /// No description provided for @radio_station_updating_success_title.
  ///
  /// In en, this message translates to:
  /// **'RADIO STATIONS'**
  String get radio_station_updating_success_title;

  /// No description provided for @radio_station_updating_success_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Updated successfully!'**
  String get radio_station_updating_success_subtitle;

  /// No description provided for @radio_station_updating_error_title.
  ///
  /// In en, this message translates to:
  /// **'RADIO STATION UPDATE ERROR!'**
  String get radio_station_updating_error_title;

  /// No description provided for @radio_station_updating_error_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Try again later.'**
  String get radio_station_updating_error_subtitle;

  /// No description provided for @radio_station_update_in_process_title.
  ///
  /// In en, this message translates to:
  /// **'UPDATING RADIO STATIONS'**
  String get radio_station_update_in_process_title;

  /// No description provided for @radio_station_update_in_process_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Try again later.'**
  String get radio_station_update_in_process_subtitle;

  /// No description provided for @rotate_the_device.
  ///
  /// In en, this message translates to:
  /// **'Rotate your device to continue'**
  String get rotate_the_device;

  /// No description provided for @import_favorites.
  ///
  /// In en, this message translates to:
  /// **'Import favorites list'**
  String get import_favorites;

  /// No description provided for @export_favorites.
  ///
  /// In en, this message translates to:
  /// **'Export favorites list'**
  String get export_favorites;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'When importing...'**
  String get importing;

  /// No description provided for @import_and_merge.
  ///
  /// In en, this message translates to:
  /// **'Import and merge:'**
  String get import_and_merge;

  /// No description provided for @merge_favorites_description.
  ///
  /// In en, this message translates to:
  /// **'Your current favorites list will be kept, and the newly imported list will be merged with it.'**
  String get merge_favorites_description;

  /// No description provided for @import_and_overwrite.
  ///
  /// In en, this message translates to:
  /// **'Import and overwrite:'**
  String get import_and_overwrite;

  /// No description provided for @overwrite_favorites_description.
  ///
  /// In en, this message translates to:
  /// **'Your current favorites list will be replaced by the newly imported list.'**
  String get overwrite_favorites_description;

  /// No description provided for @playlist_not_imported.
  ///
  /// In en, this message translates to:
  /// **'Playlist not imported...'**
  String get playlist_not_imported;

  /// No description provided for @playlist_already_exists.
  ///
  /// In en, this message translates to:
  /// **'This playlist already exists'**
  String get playlist_already_exists;

  /// No description provided for @import_playlist.
  ///
  /// In en, this message translates to:
  /// **'Import playlist \'.m3u\''**
  String get import_playlist;

  /// No description provided for @export_this_playlist.
  ///
  /// In en, this message translates to:
  /// **'Export this playlist'**
  String get export_this_playlist;

  /// No description provided for @imported_successfully.
  ///
  /// In en, this message translates to:
  /// **'Imported successfully'**
  String get imported_successfully;

  /// No description provided for @favorites_imported_successfully.
  ///
  /// In en, this message translates to:
  /// **'Imported successfully'**
  String get favorites_imported_successfully;

  /// No description provided for @favorite_radio_station_subtitle_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 radio stations} =1{1 radio station} other{{count} radio stations}}'**
  String favorite_radio_station_subtitle_plural(num count);

  /// No description provided for @added_to_blocklist_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{Added to the blocklist} other{Added to the blocklist}}'**
  String added_to_blocklist_plural(num count);

  /// No description provided for @package_license_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{Package license:} other{Package licenses:}}'**
  String package_license_plural(num count);

  /// No description provided for @license_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{1 license} other{{count} licenses}}'**
  String license_plural(num count);

  /// No description provided for @hours_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{hour} other{hours}}'**
  String hours_plural(num count);

  /// No description provided for @minutes_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{minute} other{minutes}}'**
  String minutes_plural(num count);

  /// No description provided for @created_and_songs_added_successfully_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{Created and song added successfully!} other{Created and songs added successfully!}}'**
  String created_and_songs_added_successfully_plural(num count);

  /// No description provided for @added_to_favorites_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Added to favorites} =1{Added to favorites} other{Added to favorites}}'**
  String added_to_favorites_plural(num count);

  /// No description provided for @added_to_queue_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Added to queue} =1{Added to queue} other{Added to queue}}'**
  String added_to_queue_plural(num count);

  /// No description provided for @deleted_successfully_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Deleted successfully!} =1{Deleted successfully!} other{Deleted successfully!}}'**
  String deleted_successfully_plural(num count);

  /// No description provided for @added_to_play_next_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Added to play next} =1{Added to play next} other{Added to play next}}'**
  String added_to_play_next_plural(num count);

  /// No description provided for @removed_from_the_favorite_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Removed from favorites!} =1{Removed from favorites!} other{Removed from favorites!}}'**
  String removed_from_the_favorite_plural(num count);

  /// No description provided for @removed_from_the_playlist_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Removed from this playlist!} =1{Removed from this playlist!} other{Removed from this playlist!}}'**
  String removed_from_the_playlist_plural(num count);

  /// No description provided for @song_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 songs} =1{1 song} other{{count} songs}}'**
  String song_plural(num count);

  /// No description provided for @added_successfully_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Added successfully!} =1{Added successfully!} other{Added successfully!}}'**
  String added_successfully_plural(num count);

  /// No description provided for @total_of_songs_selected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 songs selected} =1{1 song selected} other{{count} songs selected}}'**
  String total_of_songs_selected(num count);

  /// No description provided for @create_a_playlist.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Create a playlist} =1{Create a new playlist} other{Create a new playlist}}'**
  String create_a_playlist(num count);

  /// No description provided for @total_of_playlist.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 playlists} =1{Total: 1 playlist} other{Total: {count} playlists}}'**
  String total_of_playlist(num count);

  /// No description provided for @playlist_total_of_songs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{songs} =1{song} other{songs}}'**
  String playlist_total_of_songs(num count);

  /// No description provided for @total_of_songs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Total: O songs} =1{Total: 1 song} other{Total: {count} songs}}'**
  String total_of_songs(num count);

  /// No description provided for @total_of_videos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Total: O videos} =1{Total: 1 video} other{Total: {count} videos}}'**
  String total_of_videos(num count);

  /// No description provided for @multiple_shared_files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{This file was shared using the Vicyos Music app.} other{These {count} files were shared using the Vicyos Music app.}}'**
  String multiple_shared_files(num count);

  /// No description provided for @number_of_songs_in_folder.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No songs} =1{1 song} other{{count} songs}}'**
  String number_of_songs_in_folder(num count);

  /// No description provided for @number_of_videos_in_folder.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No videos} =1{1 video} other{{count} videos}}'**
  String number_of_videos_in_folder(num count);

  /// No description provided for @item_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{1 item} other{{count} items}}'**
  String item_plural(num count);

  /// No description provided for @removed_from_the_blocklist_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{Removed from the blocklist} other{Removed from the blocklist}}'**
  String removed_from_the_blocklist_plural(num count);

  /// No description provided for @blocklist_title_plural.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Blocklist:} =1{1 item blocked...} other{{count} itens blocked...}}'**
  String blocklist_title_plural(num count);

  /// No description provided for @blocklist_subtitle_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items blocked...} =1{Which one to unblock} other{Which one to unblock}}'**
  String blocklist_subtitle_count(num count);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt': {
  switch (locale.countryCode) {
    case 'BR': return AppLocalizationsPtBr();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
