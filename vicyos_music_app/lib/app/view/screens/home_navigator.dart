import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:vicyos_music/app/common_widgets/bottom_music_player_widgets/bottom_player_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/widgets/radio_bottom_player.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/screens/home_screen.dart';
import 'package:vicyos_music/app/view/screens/tablet_main_player_screen.dart';

class HomeNavigator extends StatelessWidget {
  HomeNavigator({super.key});

  final GlobalKey<NavigatorState> navigatorKeySmartphone =
      GlobalKey<NavigatorState>();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> navigatorKey2 = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to landscape mode when this screen is built
    setScreenOrientation();

    // Fetch the media folders first, if it's a tablet
    if (deviceType == DeviceType.tablet) {
      startSyncingMediaFiles(
          isFromMediaWatcherListener: false); // must return a Widget
    }

    return deviceType == DeviceType.smartphone
        ? PopScope(
            canPop: false, // Prevents back navigation
            onPopInvokedWithResult: (_, _) async {
              // If there are no more screens in the navigation stack (on the home screen), close the app
              if (!navigatorKeySmartphone.currentState!.canPop()) {
                // Here, we close the app with SystemNavigator.pop()
                SystemNavigator.pop();
              } else {
                // Otherwise, just go back to the previous screen
                navigatorKeySmartphone.currentState!.pop();
              }
            },
            child: Scaffold(
              body: Stack(
                children: [
                  Navigator(
                    key: navigatorKeySmartphone,
                    onGenerateRoute: (RouteSettings settings) {
                      return MaterialPageRoute(
                        builder: (context) {
                          return HomeScreen(context: context);
                        },
                      );
                    },
                  ),
                  StreamBuilder<bool>(
                    stream: hideMiniPlayerBottomSheetStreamController.stream,
                    builder: (context, snapshot) {
                      final hideMiniPlayer = snapshot.data ?? false;
                      if (hideMiniPlayer ||
                          isMediaPreviewBottomSheetOpen ||
                          isMultiSelectionScreenOpen) {
                        return Container();
                      } else {
                        return FutureBuilder(
                          future: Future.delayed(Duration(seconds: 1)),
                          builder: (context, futureSnapshot) {
                            if (futureSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Container(); //Return a loader o an empty container.
                            } else {
                              // After one second, it will return the BottomPlayer.
                              return Positioned(
                                right: 11, // Default 11
                                bottom: MediaQuery.of(context).padding.bottom,

                                child: BottomMusicPlayer(),
                              );
                            }
                          },
                        );
                      }
                    },
                  ),
                  StreamBuilder<bool>(
                    stream: hideMiniRadioPlayerStreamController.stream,
                    initialData: true,
                    builder: (context, snapshot) {
                      final hideRadioMiniPlayer = snapshot.data ?? false;
                      if (hideRadioMiniPlayer) {
                        return Container();
                      } else {
                        return FutureBuilder(
                          future: Future.delayed(Duration(seconds: 1)),
                          builder: (context, futureSnapshot) {
                            if (futureSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Container(); //Return a loader o an empty container.
                            } else {
                              // After one second, it will return the BottomPlayer.
                              return Positioned(
                                right: 11, // Default 11
                                bottom: MediaQuery.of(context).padding.bottom,
                                child: BottomRadioPlayer(),
                              );
                            }
                          },
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          )
        : PopScope(
            canPop: false, // Prevents back navigation
            onPopInvokedWithResult: (_, _) async {
              final rootNavigator = Navigator.of(
                context,
              ); // root navigator, includes bottom sheets and dialogs
              final nav1 = navigatorKey.currentState!;
              final nav2 = navigatorKey2.currentState!;

              if (rootNavigator.canPop()) {
                // This closes any global route (e.g., bottom sheet, dialog, full-screen modal)
                rootNavigator.pop();
              } else if (nav1.canPop()) {
                // Closes the top route from the first nested Navigator (left side)
                nav1.pop();
              } else if (nav2.canPop()) {
                // Closes the top route from the second nested Navigator (right side)
                nav2.pop();
              } else {
                // No routes left anywhere -> exit the app
                SystemNavigator.pop();
              }

              //
              // // If there are no more screens in the navigation stack (on the home screen), close the app
              // if (!navigatorKey.currentState!.canPop()) {
              //   // Here, we close the app with SystemNavigator.pop()
              //   SystemNavigator.pop();
              // } else {
              //   // Otherwise, just go back to the previous screen
              //   navigatorKey.currentState!.pop();
              //
              // }
            },
            child: Scaffold(
              body: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: Navigator(
                      key: navigatorKey,
                      onGenerateRoute: (settings) => MaterialPageRoute(
                        builder: (_) => HomeScreen(context: context),
                      ),
                    ),
                  ),
                  const VerticalDivider(
                    indent: 34,
                    endIndent: 20,
                    width: 0.1,
                    // total width of the divider (including spacing)
                    thickness: 1,
                    // thickness of the line itself
                    color: Colors.grey, // line color
                  ),
                  Expanded(
                    flex: 1,
                    child: Navigator(
                      key: navigatorKey2,
                      onGenerateRoute: (settings) => MaterialPageRoute(
                        builder: (_) => TabletMainPlayerScreen(
                          scaffoldKey: mainPlayerViewTabletKey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
