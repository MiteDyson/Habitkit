import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:provider/provider.dart';
import 'state/habit_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home/home_screen.dart';
import 'screens/settings/widget_settings_screen.dart';
import 'services/notification_service.dart';
import 'services/home_widget_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Wait for settings and habits; the native launch screen covers this.
  final provider = HabitProvider();
  await provider.ready;
  runApp(HabitKitApp(provider: provider));

  // Initialize notifications and widget callbacks after the first frame so startup is instant
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await HomeWidget.registerInteractivityCallback(
        homeWidgetBackgroundCallback,
      );
    } catch (_) {}
    final notifService = NotificationService();
    await notifService.initialize();
    await notifService.requestPermissions();
  });
}

class HabitKitApp extends StatefulWidget {
  final HabitProvider provider;
  const HabitKitApp({super.key, required this.provider});

  @override
  State<HabitKitApp> createState() => _HabitKitAppState();
}

class _HabitKitAppState extends State<HabitKitApp> {
  // Re-read on resume: widgets may have changed data, or the day rolled over.
  late final _lifecycle = AppLifecycleListener(onResume: widget.provider.reload);
  StreamSubscription<Uri?>? _widgetClickSub;

  @override
  void initState() {
    super.initState();
    _lifecycle; // Creates the lazy listener
    _initWidgetLinks();
  }

  void _initWidgetLinks() {
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_handleWidgetUri);
    _widgetClickSub = HomeWidget.widgetClicked.listen(_handleWidgetUri);
  }

  void _handleWidgetUri(Uri? uri) {
    if (uri == null) return;
    if (uri.host == 'widget-config') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => const WidgetSettingsScreen(initialTab: 1),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _widgetClickSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.provider,
      child: Consumer<HabitProvider>(
        builder: (ctx, provider, _) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'Habitkit',
            debugShowCheckedModeBanner: false,
            themeMode: provider.themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
