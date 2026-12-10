import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:codeorbit/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('DashboardHeader matches Figma 46:142 specs in English and Tamil',
      (tester) async {
    for (final locale in const [Locale('en'), Locale('ta')]) {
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
                DashboardHeader(stardustBalance: 390),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Brand name remains 'Code Orbit' in both languages.
      expect(find.text('Code Orbit'), findsOneWidget);
      expect(find.text('390'), findsOneWidget);
      expect(find.byType(SvgPicture), findsNWidgets(2));

      final brandText = tester.widget<Text>(find.text('Code Orbit'));
      expect(brandText.style?.fontFamily, 'Inter');
      expect(brandText.style?.fontSize, 19);
      expect(brandText.style?.fontWeight, FontWeight.w700);
      expect(brandText.style?.color, const Color(0xFFF6F6F3));

      final rewardText = tester.widget<Text>(find.text('390'));
      expect(rewardText.style?.fontFamily, 'Inter');
      expect(rewardText.style?.fontSize, 12);
      expect(rewardText.style?.fontWeight, FontWeight.w600);
      expect(rewardText.style?.color, const Color(0xFFFFD75F));

      // Header height without status bar should be 56px (10 + 33 + 13).
      final headerBox = tester.getSize(find.byType(DashboardHeader));
      expect(headerBox.height, 56);
    }
  });

  testWidgets('DashboardHeader has no overflow at 320px @ 1.3x scale',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: MaterialApp(
          locale: const Locale('ta'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            backgroundColor: Color(0xFF101216),
            body: Column(
              children: [
                DashboardHeader(stardustBalance: 9999),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('UserProfileNotifier persists language code in SharedPreferences',
      () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = UserProfileNotifier();
    await notifier.updateLanguageCode('ta');
    expect(notifier.state.languageCode, 'ta');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings_language_code'), 'ta');
  });
}
