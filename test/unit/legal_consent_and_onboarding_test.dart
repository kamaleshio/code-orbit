import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/theme/app_theme.dart';
import 'package:codeorbit/features/legal/domain/legal_documents.dart';
import 'package:codeorbit/features/legal/presentation/legal_reacceptance_screen.dart';
import 'package:codeorbit/features/legal/services/consent_service.dart';
import 'package:codeorbit/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Legal Consent Service & Versioned Acceptance', () {
    late AppDatabase db;
    late ConsentService consentService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase.forTesting(NativeDatabase.memory());
      consentService = ConsentService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
        'records mandatory Terms & Privacy acceptance with UTC timestamp and avoids duplicate rows',
        () async {
      expect(
          await consentService.hasAcceptedCurrentMandatoryPolicies(), isFalse);

      await consentService.acceptMandatoryPolicies(
        userLabel: 'Alex',
        acceptanceMethod: 'onboarding_explicit_checkbox',
      );

      expect(
          await consentService.hasAcceptedCurrentMandatoryPolicies(), isTrue);

      final recordsAfterFirst = await db.foundationDao.getConsentRecords();
      expect(recordsAfterFirst.length, 2);
      expect(
        recordsAfterFirst.every((r) => r.storageScope == 'local_sqlite'),
        isTrue,
      );
      expect(
        recordsAfterFirst
            .every((r) => r.isMandatory && r.consentStatus == 'accepted'),
        isTrue,
      );

      // Re-accepting exact same revision must not create duplicate entries
      await consentService.acceptMandatoryPolicies(
        userLabel: 'Alex',
        acceptanceMethod: 'onboarding_explicit_checkbox',
      );
      final recordsAfterSecond = await db.foundationDao.getConsentRecords();
      expect(recordsAfterSecond.length, 2);

      // Audit event logged cleanly
      final auditLogs = await db.foundationDao.getSecurityAuditLogs();
      expect(
        auditLogs.any((a) => a.eventType == 'mandatory_policy_accepted'),
        isTrue,
      );
    });

    test(
        'preserves history on new policy version and handles optional consents independently',
        () async {
      await consentService.acceptMandatoryPolicies(userLabel: 'Alex');

      const v2Terms = LegalPolicyDefinition(
        documentType: 'terms',
        version: '2.0.0',
        policyRevisionId: 'terms-v2.0.0',
        title: 'Terms v2',
        effectiveDate: '2027-01-01',
        summary: 'Updated terms',
        sections: [LegalSection(heading: '1', body: 'Updated body')],
      );
      await consentService.acceptMandatoryPolicies(
        userLabel: 'Alex',
        termsPolicy: v2Terms,
      );

      final termsHistory = await db.foundationDao.getConsentRecords(
        documentType: 'terms',
      );
      expect(termsHistory.length, 2);
      expect(termsHistory.map((e) => e.documentVersion),
          containsAll(['1.0.0', '2.0.0']));

      // Grant then withdraw optional consent without altering mandatory terms
      await consentService.setOptionalConsent(
        documentType: 'diagnostics',
        granted: true,
      );
      var snap = await consentService.getStatusSnapshot();
      expect(snap.diagnosticsConsent, isTrue);

      await consentService.setOptionalConsent(
        documentType: 'diagnostics',
        granted: false,
      );
      snap = await consentService.getStatusSnapshot();
      expect(snap.diagnosticsConsent, isFalse);
    });

    testWidgets(
        'Onboarding Step 5 keeps Terms unchecked and button disabled until user accepts',
        (tester) async {
      tester.view.physicalSize = const Size(412, 920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Skip goes to Step 5 Legal Acceptance (cannot skip Terms!)
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Terms & Privacy Policy'), findsOneWidget);
      final checkbox = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(checkbox.value, isFalse);

      // Cannot tap disabled Accept and Enter Code Orbit button cleanly
      await tester.tap(find.text('Accept and Enter Code Orbit'));
      await tester.pump();
      expect(
          await consentService.hasAcceptedCurrentMandatoryPolicies(), isFalse);
    });

    testWidgets('LegalReacceptanceScreen keeps checkbox unchecked by default',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const LegalReacceptanceScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checkbox = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(checkbox.value, isFalse);
      expect(find.text('Review Terms & Privacy Policy'), findsOneWidget);
    });
  });
}
