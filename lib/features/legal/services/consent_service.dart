import 'package:codeorbit/core/database/app_database.dart';
import 'package:codeorbit/core/utils/app_logger.dart';
import 'package:codeorbit/features/legal/domain/legal_documents.dart';
import 'package:codeorbit/main.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class ConsentStatusSnapshot {
  const ConsentStatusSnapshot({
    required this.installationId,
    required this.termsAccepted,
    required this.privacyAccepted,
    required this.termsVersionAccepted,
    required this.privacyVersionAccepted,
    required this.diagnosticsConsent,
    required this.remindersConsent,
    required this.history,
    required this.policyVersions,
  });

  final String installationId;
  final bool termsAccepted;
  final bool privacyAccepted;
  final String? termsVersionAccepted;
  final String? privacyVersionAccepted;
  final bool diagnosticsConsent;
  final bool remindersConsent;
  final List<ConsentRecordEntry> history;
  final List<PolicyVersionEntry> policyVersions;

  bool get mandatorySatisfied => termsAccepted && privacyAccepted;
}

/// Manages versioned policy metadata and local SQLite consent acceptance /
/// withdrawal records with transactional integrity and audit logging.
///
/// NOTE: CodeOrbit operates locally with no central backend server; consent
/// records are stored in local SQLite (`storageScope = 'local_sqlite'`).
class ConsentService {
  ConsentService(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();
  static const _kInstallationIdPref = 'legal_installation_id';

  Future<String> getOrCreateInstallationId() async {
    final existing =
        await _db.foundationDao.getPreference(_kInstallationIdPref);
    if (existing != null && existing.trim().isNotEmpty) {
      return existing.trim();
    }
    final generated = 'inst_${_uuid.v4()}';
    await _db.foundationDao.setPreference(_kInstallationIdPref, generated);
    return generated;
  }

  Future<void> ensureCurrentPoliciesSeeded() async {
    for (final policy in const [
      LegalDocumentsRegistry.currentTerms,
      LegalDocumentsRegistry.currentPrivacy,
    ]) {
      await _db.foundationDao.upsertPolicyVersion(
        PolicyVersionsCompanion.insert(
          id: '${policy.documentType}_${policy.version}',
          documentType: policy.documentType,
          version: policy.version,
          policyRevisionId: policy.policyRevisionId,
          title: policy.title,
          effectiveDate: policy.effectiveDate,
          summary: policy.summary,
          contentMarkdown: policy.toMarkdown(),
          requiresReacceptance: Value(policy.requiresReacceptance),
        ),
      );
    }
  }

  Future<bool> hasAcceptedCurrentMandatoryPolicies() async {
    final latestTerms = await _db.foundationDao.getLatestConsentForDocument(
      'terms',
    );
    final latestPrivacy = await _db.foundationDao.getLatestConsentForDocument(
      'privacy',
    );

    final termsOk = latestTerms != null &&
        latestTerms.consentStatus == 'accepted' &&
        latestTerms.documentVersion ==
            LegalDocumentsRegistry.currentTermsVersion &&
        latestTerms.policyRevisionId ==
            LegalDocumentsRegistry.currentTermsRevisionId;

    final privacyOk = latestPrivacy != null &&
        latestPrivacy.consentStatus == 'accepted' &&
        latestPrivacy.documentVersion ==
            LegalDocumentsRegistry.currentPrivacyVersion &&
        latestPrivacy.policyRevisionId ==
            LegalDocumentsRegistry.currentPrivacyRevisionId;

    return termsOk && privacyOk;
  }

  Future<ConsentStatusSnapshot> getStatusSnapshot() async {
    await ensureCurrentPoliciesSeeded();
    final installationId = await getOrCreateInstallationId();
    final latestTerms =
        await _db.foundationDao.getLatestConsentForDocument('terms');
    final latestPrivacy =
        await _db.foundationDao.getLatestConsentForDocument('privacy');
    final latestDiag =
        await _db.foundationDao.getLatestConsentForDocument('diagnostics');
    final latestRem =
        await _db.foundationDao.getLatestConsentForDocument('reminders');
    final history = await _db.foundationDao.getConsentRecords();
    final policyVersions = await _db.foundationDao.getPolicyVersions();

    return ConsentStatusSnapshot(
      installationId: installationId,
      termsAccepted: latestTerms != null &&
          latestTerms.consentStatus == 'accepted' &&
          latestTerms.documentVersion ==
              LegalDocumentsRegistry.currentTermsVersion,
      privacyAccepted: latestPrivacy != null &&
          latestPrivacy.consentStatus == 'accepted' &&
          latestPrivacy.documentVersion ==
              LegalDocumentsRegistry.currentPrivacyVersion,
      termsVersionAccepted: latestTerms?.consentStatus == 'accepted'
          ? latestTerms?.documentVersion
          : null,
      privacyVersionAccepted: latestPrivacy?.consentStatus == 'accepted'
          ? latestPrivacy?.documentVersion
          : null,
      diagnosticsConsent: latestDiag?.consentStatus == 'accepted',
      remindersConsent: latestRem?.consentStatus == 'accepted',
      history: history,
      policyVersions: policyVersions,
    );
  }

  /// Atomically records mandatory acceptance of Terms & Privacy Policy.
  /// Throws if persistence fails so the caller never navigates onward falsely.
  Future<void> acceptMandatoryPolicies({
    String? userLabel,
    String acceptanceMethod = 'explicit_checkbox_and_continue',
    LegalPolicyDefinition termsPolicy = LegalDocumentsRegistry.currentTerms,
    LegalPolicyDefinition privacyPolicy = LegalDocumentsRegistry.currentPrivacy,
  }) async {
    final nowUtc = DateTime.now().toUtc();
    final cleanLabel = (userLabel != null && userLabel.trim().isNotEmpty)
        ? userLabel.trim()
        : null;

    await _db.transaction(() async {
      await _db.foundationDao.upsertPolicyVersion(
        PolicyVersionsCompanion.insert(
          id: '${termsPolicy.documentType}_${termsPolicy.version}',
          documentType: termsPolicy.documentType,
          version: termsPolicy.version,
          policyRevisionId: termsPolicy.policyRevisionId,
          title: termsPolicy.title,
          effectiveDate: termsPolicy.effectiveDate,
          summary: termsPolicy.summary,
          contentMarkdown: termsPolicy.toMarkdown(),
          requiresReacceptance: Value(termsPolicy.requiresReacceptance),
        ),
      );
      await _db.foundationDao.upsertPolicyVersion(
        PolicyVersionsCompanion.insert(
          id: '${privacyPolicy.documentType}_${privacyPolicy.version}',
          documentType: privacyPolicy.documentType,
          version: privacyPolicy.version,
          policyRevisionId: privacyPolicy.policyRevisionId,
          title: privacyPolicy.title,
          effectiveDate: privacyPolicy.effectiveDate,
          summary: privacyPolicy.summary,
          contentMarkdown: privacyPolicy.toMarkdown(),
          requiresReacceptance: Value(privacyPolicy.requiresReacceptance),
        ),
      );

      final installationId = await getOrCreateInstallationId();
      final existingTerms =
          await _db.foundationDao.getLatestConsentForDocument('terms');
      final existingPrivacy =
          await _db.foundationDao.getLatestConsentForDocument('privacy');

      final duplicateTerms = existingTerms != null &&
          existingTerms.consentStatus == 'accepted' &&
          existingTerms.documentVersion == termsPolicy.version &&
          existingTerms.policyRevisionId == termsPolicy.policyRevisionId;

      final duplicatePrivacy = existingPrivacy != null &&
          existingPrivacy.consentStatus == 'accepted' &&
          existingPrivacy.documentVersion == privacyPolicy.version &&
          existingPrivacy.policyRevisionId == privacyPolicy.policyRevisionId;

      if (!duplicateTerms) {
        await _db.foundationDao.insertConsentRecord(
          ConsentRecordsCompanion.insert(
            id: _uuid.v4(),
            installationId: installationId,
            userLabel: Value(cleanLabel),
            documentType: 'terms',
            documentVersion: termsPolicy.version,
            termsVersion: termsPolicy.version,
            privacyVersion: privacyPolicy.version,
            policyRevisionId: termsPolicy.policyRevisionId,
            consentStatus: 'accepted',
            acceptanceMethod: acceptanceMethod,
            isMandatory: const Value(true),
            storageScope: const Value('local_sqlite'),
            acceptedAtUtc: nowUtc,
          ),
        );
      }

      if (!duplicatePrivacy) {
        await _db.foundationDao.insertConsentRecord(
          ConsentRecordsCompanion.insert(
            id: _uuid.v4(),
            installationId: installationId,
            userLabel: Value(cleanLabel),
            documentType: 'privacy',
            documentVersion: privacyPolicy.version,
            termsVersion: termsPolicy.version,
            privacyVersion: privacyPolicy.version,
            policyRevisionId: privacyPolicy.policyRevisionId,
            consentStatus: 'accepted',
            acceptanceMethod: acceptanceMethod,
            isMandatory: const Value(true),
            storageScope: const Value('local_sqlite'),
            acceptedAtUtc: nowUtc,
          ),
        );
      }

      if (!duplicateTerms || !duplicatePrivacy) {
        await _db.foundationDao.insertSecurityAuditEvent(
          id: _uuid.v4(),
          eventType: 'mandatory_policy_accepted',
          feature: 'legal_consent',
          status: 'success',
          occurredAtUtc: nowUtc,
          metadata: {
            'terms_version': termsPolicy.version,
            'privacy_version': privacyPolicy.version,
            'method': acceptanceMethod,
            'storage_scope': 'local_sqlite',
          },
        );
      }
    });

    AppLogger.instance.info(
      'mandatory_consent_recorded',
      feature: 'legal_consent',
      message:
          'Recorded mandatory consent terms=${termsPolicy.version}, privacy=${privacyPolicy.version}',
    );
  }

  /// Stores independent optional consents (`diagnostics`, `reminders`) without
  /// bundling them into mandatory Terms acceptance.
  Future<void> setOptionalConsent({
    required String documentType,
    required bool granted,
    String acceptanceMethod = 'settings_toggle',
    String? userLabel,
  }) async {
    assert(
      documentType == 'diagnostics' ||
          documentType == 'reminders' ||
          documentType == 'analytics',
      'Optional consent documentType must be diagnostics, reminders, or analytics',
    );
    final status = granted ? 'accepted' : 'withdrawn';
    final nowUtc = DateTime.now().toUtc();

    await _db.transaction(() async {
      final installationId = await getOrCreateInstallationId();
      final latest =
          await _db.foundationDao.getLatestConsentForDocument(documentType);
      if (latest != null &&
          latest.consentStatus == status &&
          latest.documentVersion ==
              LegalDocumentsRegistry.currentPrivacyVersion) {
        return;
      }

      await _db.foundationDao.insertConsentRecord(
        ConsentRecordsCompanion.insert(
          id: _uuid.v4(),
          installationId: installationId,
          userLabel: Value(
            (userLabel != null && userLabel.trim().isNotEmpty)
                ? userLabel.trim()
                : null,
          ),
          documentType: documentType,
          documentVersion: LegalDocumentsRegistry.currentPrivacyVersion,
          termsVersion: LegalDocumentsRegistry.currentTermsVersion,
          privacyVersion: LegalDocumentsRegistry.currentPrivacyVersion,
          policyRevisionId:
              '${documentType}_v${LegalDocumentsRegistry.currentPrivacyVersion}',
          consentStatus: status,
          acceptanceMethod: acceptanceMethod,
          isMandatory: const Value(false),
          storageScope: const Value('local_sqlite'),
          acceptedAtUtc: nowUtc,
        ),
      );

      await _db.foundationDao.insertSecurityAuditEvent(
        id: _uuid.v4(),
        eventType:
            granted ? 'optional_consent_granted' : 'optional_consent_withdrawn',
        feature: 'legal_consent',
        status: 'success',
        occurredAtUtc: nowUtc,
        metadata: {
          'document_type': documentType,
          'consent_status': status,
          'method': acceptanceMethod,
        },
      );
    });
  }
}

final consentServiceProvider = Provider<ConsentService>((ref) {
  final db = ref.watch(databaseProvider);
  return ConsentService(db);
});

final consentSnapshotFutureProvider =
    FutureProvider<ConsentStatusSnapshot>((ref) {
  return ref.watch(consentServiceProvider).getStatusSnapshot();
});

final consentHistoryStreamProvider =
    StreamProvider<List<ConsentRecordEntry>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.foundationDao.watchConsentRecords();
});
