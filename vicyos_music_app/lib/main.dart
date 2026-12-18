import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/screen_orientation/is_tablet.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/splash_screen/splash_screen.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/l10n/get_system_locale.dart';

import 'l10n/app_localizations.dart';

// Update and upgrade packages
// flutter pub get
// flutter pub upgrade

// Refresh the AppLocalizations (translations)
// flutter gen-l10n

// Analyzes possible corrections on my project
// dart analyze

// Show corrections that can be applied on my project
// dart fix --dry-run

// Automatically apply the available corrections
// dart fix --apply

void main() async {
  // Init WidgetsBinding
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  bool _deviceTypeInitialized = false;

  @override
  void initState() {
    super.initState();

    systemStatusAndNavigationBarMainTheme();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_deviceTypeInitialized) {
      setDeviceType(context);

      _deviceTypeInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_deviceTypeInitialized) {
      return const SizedBox.shrink();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && navigatorKey.currentState!.canPop()) {
          navigatorKey.currentState!.pop();
        }
      },
      child: MaterialApp(
        navigatorKey: navigatorKey,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.0)),
            child: child!,
          );
        },
        locale: getAppLocale(),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        title: "Vicyos Music",
        theme: ThemeData(
          fontFamily: "RobotoRegular",
          textTheme: TextTheme(
            bodyMedium: const TextStyle(
              height: 1.4,
              fontVariations: [FontVariation('wdth', 103)],
              letterSpacing: 0.2,
            ),
            titleLarge: const TextStyle(
              fontVariations: [FontVariation('wdth', 103)],
              letterSpacing: 0.2,
            ),
          ),
          scaffoldBackgroundColor: TColor.bg,
          colorScheme: ColorScheme.fromSeed(
            brightness: Brightness.dark,
            seedColor: TColor.primary,
          ),
          useMaterial3: false,
        ),
        home: LandscapeOnlyApp(child: SplashScreen()),
      ),
    );
  }
}

class LandscapeOnlyApp extends StatelessWidget {
  const LandscapeOnlyApp({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.orientationOf(context);

    if (orientation == Orientation.portrait &&
        deviceType == DeviceType.tablet) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.screen_rotation, size: 74),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(context)!.rotate_the_device,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }

    return child;
  }
}
