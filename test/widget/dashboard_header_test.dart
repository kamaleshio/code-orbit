import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/core/widgets/orbit_logo.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'DashboardHeader renders Code Orbit brand and streak pill in English',
      (tester) async {
    for (final locale in const [Locale('en')]) {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            backgroundColor: Color(0xFF101216),
            body: Column(
              children: [
                DashboardHeader(currentStreak: 12),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Brand name remains 'Code Orbit'.
      expect(find.text('Code Orbit'), findsOneWidget);
      expect(find.text('12 Days'), findsOneWidget);
      expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
      expect(find.byType(CodeOrbitBrandLogo), findsOneWidget);

      final brandText = tester.widget<Text>(find.text('Code Orbit'));
      expect(brandText.style?.fontFamily, 'Inter');
      expect(brandText.style?.fontSize, 19);
      expect(brandText.style?.fontWeight, FontWeight.w700);
      expect(brandText.style?.color, const Color(0xFFF6F6F3));

      final streakText = tester.widget<Text>(find.text('12 Days'));
      expect(streakText.style?.fontFamily, 'Inter');
      expect(streakText.style?.fontSize, 12);
      expect(streakText.style?.fontWeight, FontWeight.w600);
      expect(streakText.style?.color, const Color(0xFFFFD75F));

      // Header height without status bar remains compact and matches brand bar height.
      final headerBox = tester.getSize(find.byType(DashboardHeader));
      expect(headerBox.height, closeTo(56, 2));
    }
  });

  testWidgets(
      'DashboardHeader uses singular Day for 1 and has no overflow at 320px @ 1.3x scale',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            backgroundColor: Color(0xFF101216),
            body: Column(
              children: [
                DashboardHeader(currentStreak: 1),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 Day'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('UserProfileNotifier enforces English-only locale in SharedPreferences',
      () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = UserProfileNotifier();
    await notifier.updateLanguageCode('ta');
    expect(notifier.state.languageCode, 'en');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings_language_code'), 'en');
  });
}
