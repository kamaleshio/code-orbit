import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:codeorbit/app/router.dart';
import 'package:codeorbit/core/constants/app_strings.dart';
import 'package:codeorbit/core/theme/app_theme.dart';

class CodeOrbitApp extends StatelessWidget {
  const CodeOrbitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
    );
  }
}
