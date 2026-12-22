/// Versioned, honest legal documents and structured policy definitions for CodeOrbit.
///
/// IMPORTANT: Legal copy marked with [PLACEHOLDER: ...] or
/// "REQUIRES PROFESSIONAL LEGAL REVIEW" must be completed and reviewed by qualified
/// legal counsel before public distribution under applicable laws (including
/// India's Digital Personal Data Protection Act, 2023 and DPDP Rules, 2025,
/// and Google Play / store policies).
class LegalPolicyDefinition {
  const LegalPolicyDefinition({
    required this.documentType,
    required this.version,
    required this.policyRevisionId,
    required this.title,
    required this.effectiveDate,
    required this.summary,
    required this.sections,
    this.requiresReacceptance = true,
  });

  final String documentType; // 'terms' | 'privacy'
  final String version;
  final String policyRevisionId;
  final String title;
  final String effectiveDate;
  final String summary;
  final List<LegalSection> sections;
  final bool requiresReacceptance;

  String toMarkdown() {
    final buffer = StringBuffer()
      ..writeln('# $title')
      ..writeln('Version: $version ($policyRevisionId)')
      ..writeln('Effective Date: $effectiveDate')
      ..writeln('\n$summary\n');
    for (final s in sections) {
      buffer
        ..writeln('## ${s.heading}')
        ..writeln('${s.body}\n');
    }
    return buffer.toString();
  }
}

class LegalSection {
  const LegalSection({
    required this.heading,
    required this.body,
  });

  final String heading;
  final String body;
}

class LegalDocumentsRegistry {
  LegalDocumentsRegistry._();

  static const String currentTermsVersion = '1.0.0';
  static const String currentTermsRevisionId = 'terms-v1.0.0-2026-12-21';

  static const String currentPrivacyVersion = '1.0.0';
  static const String currentPrivacyRevisionId = 'privacy-v1.0.0-2026-12-21';

  static const String effectiveDateLabel = '2026-12-21';

  static const String placeholderNotice =
      'Legal review required: Operator legal entity, physical/registered address, '
      'and Grievance/DPO contact placeholders must be finalized before commercial or public release.';

  static const LegalPolicyDefinition currentTerms = LegalPolicyDefinition(
    documentType: 'terms',
    version: currentTermsVersion,
    policyRevisionId: currentTermsRevisionId,
    title: 'Terms & Conditions',
    effectiveDate: effectiveDateLabel,
    summary:
        'Please review and explicitly accept these Terms & Conditions to use CodeOrbit. '
        'Acceptance is never automatic and applies only after you confirm below.\n\n'
        '[NOTICE: Draft template — $placeholderNotice]',
    requiresReacceptance: true,
    sections: [
      LegalSection(
        heading: '1. Application Purpose',
        body:
            'CodeOrbit is a local-first Android coding practice tracker designed to help you log solved coding problems, organize notes and visual sketches, set optional study reminders, and optionally synchronize practice records with third-party platforms you connect.',
      ),
      LegalSection(
        heading: '2. Operator Identity & Placeholder Information',
        body:
            'Publisher / Data Fiduciary: [PLACEHOLDER: Insert Legal Entity or Individual Developer Name]\n'
            'Registered Address: [PLACEHOLDER: Insert Complete Postal / Registered Address]\n'
            'Support & Grievance Contact: [PLACEHOLDER: Insert Valid Support / Grievance Officer Email & Response SLA]\n'
            'Governing Jurisdiction: [PLACEHOLDER: Insert Applicable Jurisdiction / Courts]',
      ),
      LegalSection(
        heading: '3. Account, Profile & User Responsibilities',
        body:
            'You are responsible for the accuracy of profile details you enter (such as display name and weekly goal) and for safeguarding your device, screen lock, and any third-party accounts you connect. You must not enter sensitive government IDs, payment details, or unrelated sensitive personal data into freeform notes or profile fields.',
      ),
      LegalSection(
        heading: '4. Supported Platform Integrations (Read & Write Scopes)',
        body:
            'Connecting third-party coding platforms is optional. CodeOrbit works offline for manual tracking without any integration.\n'
            '• LeetCode (Public Username Mode — Read-Only): Fetches public profile counts and publicly exposed recent accepted submissions.\n'
            '• LeetCode (Signed-In Session Mode — Read-Only): When you sign in through the embedded login view or supply session cookies, CodeOrbit uses your local session strictly to read your submission history, accepted solution code, and problem notes on your own account.\n'
            '• Codeforces (Public Handle — Read-Only): Fetches public user rating and accepted submissions.\n'
            '• GitHub (OAuth Device Flow — Write to Selected Repository Only): Requests "public_repo" by default, or "repo" only if you explicitly enable private repository access. Commits solutions, notes, sketches, and README summaries solely to the repository you choose or create.',
      ),
      LegalSection(
        heading: '5. Third-Party Service Dependencies',
        body:
            'CodeOrbit is an independent tool and is not affiliated with, endorsed by, or sponsored by LeetCode, Codeforces, or GitHub. Third-party APIs—especially unofficial endpoints—may change, rate-limit, restrict access, or become unavailable without notice. Your use of those services remains subject to their respective terms and policies.',
      ),
      LegalSection(
        heading: '6. User-Submitted Data & Intellectual Property',
        body:
            'You retain ownership of the source code, study notes, visual sketches, and templates you author inside CodeOrbit. Problem titles, links, tags, and external platform identifiers remain the property of their respective platform owners and authors.',
      ),
      LegalSection(
        heading: '7. Acceptable Use',
        body:
            'You agree not to use CodeOrbit to automate abuse, circumvent anti-bot checks or access controls, scrape accounts you do not own, exceed platform rate limits intentionally, or redistribute third-party copyrighted content unlawfully.',
      ),
      LegalSection(
        heading: '8. Security Responsibilities',
        body:
            'CodeOrbit stores authentication tokens and session cookies in Android Keystore-backed secure storage. However, standard practice history tables and exported backups remain unencrypted SQLite/JSON/CSV files protected by Android OS sandboxing. Always keep your device OS updated and revoke OAuth or session tokens if a device is lost or shared.',
      ),
      LegalSection(
        heading: '9. Availability & Service Limitations',
        body:
            'CodeOrbit is provided on an "AS IS" and "AS AVAILABLE" basis without warranties of uninterrupted availability, completeness of third-party public API histories (for example, LeetCode\'s public endpoint limit of recent submissions), or prevention of device-level hardware failure.',
      ),
      LegalSection(
        heading: '10. Data Retention, Deletion & Account Disconnection',
        body:
            'Data stays locally on your device until you delete individual items (which move to a 30-day Recently Deleted bin or can be purged immediately), disconnect an integration, erase all local data in Settings, or uninstall the app. Disconnecting a platform deletes local session credentials and optionally removes imported rows; revoking GitHub app access or deleting files already pushed to GitHub must be completed in your GitHub account.',
      ),
      LegalSection(
        heading: '11. Limitation of Liability',
        body:
            'To the maximum extent permitted by applicable law, the publisher shall not be liable for indirect, incidental, consequential, or data-loss damages arising from device loss, third-party API changes, or reliance on practice statistics. [PLACEHOLDER: Counsel to align liability caps and mandatory statutory carve-outs under applicable law.]',
      ),
      LegalSection(
        heading: '12. Changes to Terms',
        body:
            'When material changes are made to these Terms, the document version and revision identifier are updated. CodeOrbit preserves your historical consent records and will prompt you to review and actively accept the updated Terms before continuing where re-acceptance is required.',
      ),
    ],
  );

  static const LegalPolicyDefinition currentPrivacy = LegalPolicyDefinition(
    documentType: 'privacy',
    version: currentPrivacyVersion,
    policyRevisionId: currentPrivacyRevisionId,
    title: 'Privacy Policy',
    effectiveDate: effectiveDateLabel,
    summary:
        'This Privacy Policy accurately reflects how CodeOrbit processes and protects '
        'your data on-device and when communicating directly with third-party platforms.\n\n'
        '[NOTICE: Draft template — ${LegalDocumentsRegistry.placeholderNotice}]',
    requiresReacceptance: true,
    sections: [
      LegalSection(
        heading: '1. Summary & Architecture (No CodeOrbit Cloud Backend)',
        body:
            'CodeOrbit is a local-first Android application. There is NO CodeOrbit-operated remote server, cloud database, advertising SDK, or third-party behavioral analytics tracker bundled in this application. When you connect LeetCode, Codeforces, or GitHub, your device communicates directly with those third-party services over HTTPS.',
      ),
      LegalSection(
        heading: '2. Data Collected & Stored Locally',
        body:
            '• Profile Preferences (SharedPreferences / SQLite): Display name, weekly practice goal, language preference, motion settings, and onboarding completion status.\n'
            '• Practice & Learning Records (Local SQLite Database): Problem titles, platforms, difficulties, topics, timestamps, submission counts, notes, SVG sketches, templates, and solution source code you write or import.\n'
            '• Integration Metadata (Local SQLite): Connected usernames/handles, sync timestamps, sync cursors, and repository owner/name/branch settings.\n'
            '• Credentials (Android Keystore-backed Secure Storage): GitHub OAuth access tokens and, if you choose Tier 2 sign-in, LeetCode LEETCODE_SESSION and csrftoken cookies.\n'
            '• Legal Consent & Security Audit Trail (Local SQLite): Terms/Privacy versions, anonymous local installation identifier, UTC timestamps, acceptance methods, optional consent toggles, and non-secret security events.',
      ),
      LegalSection(
        heading: '3. How Storage & Transmission Work (Honest Disclosures)',
        body:
            '• Secure Storage vs. SQLite: Tokens and cookies are stored only in encrypted flutter_secure_storage. The main SQLite practice database is protected by Android OS app-sandbox file permissions (`allowBackup="false"`) and does NOT apply additional app-level SQLCipher encryption.\n'
            '• Not End-to-End Encrypted Cloud: Because CodeOrbit has no remote sync backend, practice records remain on your device unless you choose to push solutions to GitHub or export a JSON/CSV/diagnostic file via the Android share sheet.\n'
            '• Network Requests: When enabled by you, requests go strictly over HTTPS directly from your device to leetcode.com, codeforces.com, or api.github.com / github.com.',
      ),
      LegalSection(
        heading: '4. Optional Permissions & Controls',
        body:
            '• Notifications (POST_NOTIFICATIONS): Requested only when you choose to configure practice reminders. You can skip onboarding reminders or revoke notification permissions anytime in Android System Settings.\n'
            '• Optional Consents: Diagnostic logging enhancement and local reminder scheduling are stored independently from mandatory Terms acceptance and can be toggled on or withdrawn at any time from Settings -> Privacy & Consent.',
      ),
      LegalSection(
        heading: '5. Diagnostics & Log Redaction',
        body:
            'Diagnostic logs remain in a rotating local file on your device and are never uploaded automatically. Bearer tokens, cookies, CSRFTokens, OAuth codes, and email addresses are redacted before logs are stored or displayed. Only you can initiate sharing a diagnostics bundle.',
      ),
      LegalSection(
        heading: '6. Data Retention & Deletion Rights',
        body:
            '• Soft Delete & Purge: Deleted problems are retained in Recently Deleted for up to 30 days unless purged sooner.\n'
            '• Full Local Erasure: Settings -> Reset & Disconnect -> "Erase All Local Data" deletes local SQLite tables (including practice data, reminders, consent records, and logs), wipes Secure Storage credentials, clears WebView cookies/storage, and cancels scheduled notifications.\n'
            '• Disconnection & Export: Settings -> Privacy & Consent allows you to export all personal/practice/consent data (JSON/CSV), withdraw optional consents, or disconnect accounts.',
      ),
      LegalSection(
        heading:
            '7. Applicable Data Protection Rights (Including DPDP Act, 2023 Notice)',
        body:
            "Subject to applicable law (including India's Digital Personal Data Protection Act, 2023 and DPDP Rules, 2025 once applicable, as well as similar regional rights), you have the right to clear itemized notice before processing, active affirmative consent, right to withdraw optional consent as easily as it was given, right to access and export your data, right to correction, and right to erasure.\n"
            'Because CodeOrbit processes data strictly on your device and does not operate a central server, access, correction, export, withdrawal, and erasure controls execute directly inside Settings.\n'
            'Data Fiduciary / Grievance Officer Contact: [PLACEHOLDER: Insert Data Fiduciary Name, Physical Address, Grievance Officer Name & Contact Email before release — Counsel review required.]',
      ),
    ],
  );

  static LegalPolicyDefinition? findPolicy(
      String documentType, String version) {
    if (documentType == 'terms' && version == currentTerms.version) {
      return currentTerms;
    }
    if (documentType == 'privacy' && version == currentPrivacy.version) {
      return currentPrivacy;
    }
    return null;
  }
}
