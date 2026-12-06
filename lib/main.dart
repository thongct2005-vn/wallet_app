import 'dart:async';

import 'package:app/core/services/app_bootstrap.dart';
import 'package:app/core/services/connectivity_service.dart';
import 'package:app/core/services/firebase_bootstrap.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/network_status_banner.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GestureBinding.instance.resamplingEnabled = true;
  // Khởi tạo Firebase song song thay vì chờ tuần tự với các API khởi động.
  unawaited(ensureFirebaseInitialized().catchError((_) {}));
  final initialScreen = await resolveInitialScreen();
  runApp(MainApp(initialScreen: initialScreen));
}

class MainApp extends StatefulWidget {
  final Widget initialScreen;

  const MainApp({super.key, required this.initialScreen});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  static final ThemeData _lightTheme = AppTheme.light();

  @override
  void initState() {
    super.initState();
    unawaited(ConnectivityService.instance.initialize());
    // Gỡ Native Splash ngay sau khi frame đầu tiên của màn hình đích vẽ xong.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SplashBridge.hide();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('vi', 'VN'),
        Locale('en', 'US'),
      ],
      locale: const Locale('vi', 'VN'),
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: _lightTheme,
      builder: (context, child) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: NetworkStatusOverlay(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: widget.initialScreen,
    );
  }
}
