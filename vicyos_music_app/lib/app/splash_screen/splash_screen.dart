import 'package:material_ui/material_ui.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:vicyos_music/app/navigation_animation/some_screen_navigation_animation.dart';
import 'package:vicyos_music/app/on_init_app/on_init_app.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/app/view/screens/home_navigator.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Start initialization after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  // Handles app initialization and navigation
  Future<void> _init() async {
    await onInitPlayer(); // Initialize everything (players, DB, etc.)

    // Ensure minimum splash time of 2 seconds
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      splashFadeTransition(context, HomeNavigator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Apply system UI theme (status bar / navigation bar)
    systemStatusAndNavigationBarMainTheme();

    // Set preferred screen orientation
    setScreenOrientation();

    // UI is now clean: no side effects here
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo
            Image.asset(
              "assets/img/vicyos_logos/vicyos_music_icon_lable_transparent_bigger.png",
              width: 200,
              height: 200,
            ),

            const SizedBox(height: 30),

            // Loading animation
            LoadingAnimationWidget.staggeredDotsWave(size: 60),
          ],
        ),
      ),
    );
  }
}
