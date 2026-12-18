import 'package:material_ui/material_ui.dart';

class AppLifecycleHandler with WidgetsBindingObserver {
  static final AppLifecycleHandler _instance = AppLifecycleHandler._internal();

  factory AppLifecycleHandler() => _instance;

  AppLifecycleHandler._internal();

  VoidCallback? onBackground;
  VoidCallback? onForeground;
  VoidCallback? onAppClosed;

  // When it lost focus (multitasks, notification, incoming call, etc)
  VoidCallback? onInactive;

  bool _isInitialized = false;

  void init({
    VoidCallback? onBackground,
    VoidCallback? onForeground,
    VoidCallback? onAppClosed,
    VoidCallback? onInactive,
  }) {
    if (_isInitialized) return;

    this.onBackground = onBackground;
    this.onForeground = onForeground;
    this.onAppClosed = onAppClosed;
    this.onInactive = onInactive;

    WidgetsBinding.instance.addObserver(this);
    _isInitialized = true;
  }

  void dispose() {
    if (!_isInitialized) return;

    WidgetsBinding.instance.removeObserver(this);
    _isInitialized = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        onForeground?.call();
        break;

      case AppLifecycleState.inactive:
        // When it lost focus (multitasks, notification, incoming call, etc)
        onInactive?.call();
        break;

      case AppLifecycleState.paused:
        onBackground?.call();
        break;

      case AppLifecycleState.detached:
        onAppClosed?.call();
        break;

      default:
        break;
    }
  }
}
