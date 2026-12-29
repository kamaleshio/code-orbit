/// Centralized configuration for the Developer section and open-source links.
class DeveloperInfo {
  const DeveloperInfo({
    required this.name,
    required this.role,
    required this.githubUrl,
    required this.linkedinUrl,
    required this.repositoryUrl,
    required this.forkRepositoryUrl,
    required this.contributeUrl,
  });

  final String name;
  final String role;
  final String githubUrl;
  final String linkedinUrl;
  final String repositoryUrl;
  final String forkRepositoryUrl;
  final String contributeUrl;
}

const DeveloperInfo kDeveloperInfo = DeveloperInfo(
  name: 'Kamalesh',
  role: 'Creator & Maintainer · Code Orbit',
  githubUrl: 'https://github.com/kamaleshio',
  linkedinUrl: 'https://www.linkedin.com/in/kamaleshio',
  repositoryUrl: 'https://github.com/kamaleshio/code-orbit',
  forkRepositoryUrl: 'https://github.com/kamaleshio/code-orbit/fork',
  contributeUrl:
      'https://github.com/kamaleshio/code-orbit#found-a-bug-have-an-idea-want-to-improve-the-orbit',
);

/// Shared independent trademark notice required when displaying third-party
/// coding platform names and logos.
const String kPlatformTrademarkDisclaimer =
    'CodeOrbit is an independent application and is not affiliated with, '
    'endorsed by, or sponsored by LeetCode, CodeChef, HackerRank, Codeforces, '
    'or GitHub. All product names and logos remain the property of their '
    'respective owners.';
