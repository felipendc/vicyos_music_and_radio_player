### Vicyos Music & Radio Player

A Flutter application that allows users to `play audio files from local storage` and listen to `radio streaming`.

### Screenshots

Basic screenshots of the app to give users a visual preview of the Vicyos Music & Radio Player interface.

<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/1.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/15.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/permission.png">


 <br />
 
### What motivated me to create the Vicyos Music & Radio Player?  <br />
- The main reason I decided to create the Vicyos Music & Radio Player was my need for a Playback Speed feature  <br />
with a step size of 0.1x instead of the 0.5x found in most apps.  <br />
- `As I'm learning English`, having a Playback Speed with a `step size of 0.1x` allows me to slow down <br />
some podcasts `more precisely` for practicing English Listening.

 <br />

### Vicyos Music & Radio Player download link:
- Download the Vicyos Music & Radio Player: [Google Play Store link](https://play.google.com/store/apps/details?id=com.vicyos.music&pli=1)

 <br />
 
### Features

- Display all the folders containing audio files in '/storage/emulated/0/Music/'.
- Dark UI inspired by [CodeForAny - Music App Tutorial](https://youtube.com/playlist?list=PLzcRC7PA0xWRXGSJZOyD5_SXyGIRt6VFr)
- Animations to enhance the user experience.
- Play a song from a folder, play all the from a folder, or add a folder to the current playlist.
- Play, pause, skip, rewind 5 or go forward 5 seconds, control volume from the player screen, or even seek to a specific part of the song.
- Search for songs, add to play next, delete files, share songs, preview a song, and more!
- Minimalistic and intuitive user interface.
- Radio stations: `A small selection of simple stations` that I frequently listen to in Portuguese and English.
- Radio station stream recording: Record radio station streams.
- Sleep timer: Turn off the radio or stop music or playlist playback after a user-defined time.
- Preview a song while listening to a radio station or another song.
- Preview songs on the multi-selection screen.

  
### Getting Started

These instructions will help you get a copy of this project up and running on your local machine for development and testing purposes.

<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/how-it-should-look-like_01.png">
<!-- <img src="https://github.com/felipendc/vicyos_music_player_flutter/blob/main/others/SCREENSHOTS_DEMO/how-it-should-look-like_02.png"> -->

### This project is currently compatible with:

#### Java 21 (LTS):

- Java Version: `21.0.9+10`
- Azul Zulu: `21.46.19`
- Link: [Click here](https://www.azul.com/downloads/?version=java-21-lts&os=windows&architecture=x86-64-bit&package=jdk#zulu)

<!--
> If you run flutter doctor and get this error:  <br />
> [!] Android Studio, X Unable to determine bundled Java version. <br />
>
> To fix it, got to `project_folder/android/`, then open a cmd window and run: <br />
> flutter clean <br />
> gradlew wrapper --gradle-version 8.10.2 --distribution-type bin <br />
-->

#### Android Studio:

- Android Studio Rabbit 3 | `2026.2.3 RC 1 November 11, 2026`
- Windows (64-bit): `android-studio-rabbit3-rc1-windows.exe (1.5 GB)`
- LINK: [Android Studio archive](https://developer.android.com/studio/archive)
- Direct link: [Click here](https://edgedl.me.gvt1.com/android/studio/install/2026.2.3.4/android-studio-rabbit3-rc1-windows.exe)
- Flutter plugin for Android Studio: [Plugin download page](https://plugins.jetbrains.com/plugin/9212-flutter)

#### Flutter 3.50.3-stable:

- Channel: `Stable`
- Flutter version: `3.50.3-stable x64`
- Dart version: `3.14.3 stable for "windows_x64"`
- File name: `flutter_windows_3.50.3-stable.zip`
- LINK: [Flutter archive](https://docs.flutter.dev/release/archive)
- Direct link: [Click here](https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.50.3-stable.zip)
- How to install Flutter and set it up: [Go to Flutter doc page](https://flutter.dev/docs/get-started/install)

#### Git for Windows:

- Git for Windows: [Download page](https://gitforwindows.org/)

#### Visual Studio Code:

- Visual Studio - develop Windows apps (Visual Studio Community): [Download page](https://visualstudio.microsoft.com/pt-br/)

#### VS Code:

- Visual Studio Code: [Download page](https://code.visualstudio.com/)
- Flutter extension for VS Code: [Download page](https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter)

 
##

#### Vicyos Music & Radio Player Plugins
- Link [Click here](https://github.com/VicyosMusicPlayerPlugins)

##

 <br />
 
### Downloading this project

Shallow clone this repository: `git clone --depth 1 https://github.com/felipendc/vicyos_music_player_flutter.git` <br />
Navigate to the project directory: `cd vicyos_music_player_flutter/vicyos_music_app` <br />


### Installing or Compiling


0. Open VS Code Editor or Android Studio (recommended)
1. Run `flutter clean` to make a clean build and avoid potential build errors.
2. Run `flutter pub get` to install the required dependencies.
3. Connect your device to the PC or start an emulator.
4. Run `flutter run` to launch the app in debug mode.
5. Or better yet! Build the App APK in release mode, the app will be much smoother: `flutter clean; flutter pub get; flutter build apk --release`
6. Or just double click the file `BUILD_APP_WITH_WINDOWS.bat` if you are running Windows.
7. The app will be built in `{projectDir}/build/app/outputs/flutter-apk/vicyos_music_app_v{version}_release.apk"`
8. If the app won't list the audio folders once you open it up, make sure to grant permissions to acess and read the media files in the music folder.
9. Make sure to disable "MIUI battery optimisations" otherwise, MIUI will force stop the player "when/while" you're listening to a song with the app in the background or when the screen is locked or turned off.

### Dependencies

This project uses the following dependencies:

- `audioplayers: 6.7.0` - A Flutter plugin to play multiple simultaneously audio files, works for Android, iOS, Linux, macOS, Windows, and web.
- `just_audio: 0.10.5` - A powerful audio player for Flutter applications.
- `audio_session: 0.2.3` Sets the iOS audio session category and Android audio attributes for your app, and manages your app's audio focus, mixing and ducking behaviour.
- `just_audio_background: 0.0.1-beta.17` An add-on for just_audio that supports background playback and media notifications
- `audio_service: 0.18.18` Flutter plugin to play audio in the background while the screen is off
- `provider: 6.1.2` A wrapper around InheritedWidget to make them easier to use and more reusable.
- `path_provider: 2.1.3` - Provides access to the device's file system paths.
- `path: 1.9.0` - Provides utilities for handling file and directory paths.
<!-- - `media_info: 0.12.0+2` Platform services exposed to Flutter apps. -->
- `sleek_circular_slider: 2.1.0` A highly customizable circular slider/progress bar & spinner for Flutter.
<!-- - `flutter_media_metadata: 1.0.0+1` A Flutter plugin to read metadata of media files. -->
- `volume_controller: 3.5.0` A Flutter volume plugin for ios and android control system volume.
- `file_picker: 12.0.0-beta.5` A package that allows you to use a native file explorer to pick single or multiple absolute file paths, with extension filtering support.
- `permission_handler: 12.0.1` - Handles runtime permissions for accessing device features.
- `flutter_native_splash: 2.4.7` Customize Flutter's default white native splash screen with background color and splash image.
- `music_visualizer: 1.0.6` This plugin help developers to show a music wave through animation.
<!-- - `get: 4.6.6` Open screens/snackbars/dialogs without context, manage states and inject dependencies easily with GetX. -->
- `uuid: 4.5.2` RFC4122 (v1, v4, v5, v6, v7, v8) UUID Generator and Parser for Dart.
- `flutter_launcher_icons: 0.14.3` A package which simplifies the task of updating your Flutter app's launcher icon.
- `marquee: 2.3.0` A Flutter widget that scrolls text infinitely. Provides many customizations including custom scroll directions, durations, curves as well as pauses after every round.
- `share_plus 13.1.0` Flutter plugin for sharing content via the platform share UI, using the ACTION_SEND intent on Android and UIActivityViewController on iOS.
<!-- - `flutter_media_delete 1.0.1` TA Flutter plugin designed for deleting media files using scoped storage on Android versions Q (API 29) and above. -->
- `loading_animation_widget 1.3.0` Loading animation or loading spiner or loader. It's used to show loading animation when the app is in loading state or something is processing for uncertain time.
- `http: 1.6.0` - A composable, multi-platform, Future-based API for HTTP requests..
- `sqflite: 2.4.6` - Flutter plugin for SQLite, a self-contained, high-reliability, embedded, SQL database engine.
- `flutter_sound: 9.30.0` - Flutter Sound is a library package allowing you to play and record audio for : iOS; Android; Web.
- `ffmpeg_kit_flutter_new: 4.1.0` - FFmpeg Kit for Flutter with Full GPL and updated bindings. Supports Android, iOS and macOS platforms.
- `media_scanner: ^2.2.0` - Media scanner is library for scan new Media in Gallery, Only work in Android.
- `url_launcher: 6.3.2` - Flutter plugin for launching a URL. Supports web, phone, SMS, and email schemes.
- `package_info_plus: ^10.1.0` - Flutter plugin for querying information about the application package, such as CFBundleVersion on iOS or versionCode on Android.
- `in_app_purchase: ^3.2.3` - A storefront-independent API for purchases in Flutter apps.
- `shared_preferences: ^2.5.5` - Flutter plugin for reading and writing simple key-value pairs. Wraps NSUserDefaults on iOS and SharedPreferences on Android.


  
  
  

### Submit a pull request

1. Fork the project.
2. Create your feature branch: `git checkout -b feature/new-feature`
3. Commit your changes: `git commit -am 'Add a new feature'`
4. Push to the branch: `git push origin feature/new-feature`
5. Open a pull request.

### Acknowledgments

- The Dark UI theme is based on [CodeForAny - Music App Tutorial](https://youtube.com/playlist?list=PLzcRC7PA0xWRXGSJZOyD5_SXyGIRt6VFr)
- Shoutout to the Flutter community for their support and resources.
- [svgrepo:](https://www.svgrepo.com/), [flaticon:](https://www.flaticon.com/), [Google Fonts:](https://fonts.google.com/icons), and [icons8:](https://icons8.com.br/) for the Icons.
- [logrocket:](https://blog.logrocket.com/flutter-slider-widgets-deep-dive-with-examples/) for the volume slider theme.

### Vicyos Music & Radio Player Screenshots

<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/1_new_thumbnail.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/2_new_radio.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/3_new_sleep_timer.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/4_new_fav_select_speed.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/5_new_blocklist.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/6_new_fav_prev_search.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/7_eng_tablet_media.png">
<img src="https://github.com/felipendc/vicyos_music_and_radio_player/blob/main/ilustrative_images/8_eng_tablet_radio.png">

