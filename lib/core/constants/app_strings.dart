class AppStrings {
  const AppStrings._();

  static const String appName = 'Code Orbit';
  static const String appTagline = 'Keep your coding practice in orbit';
  static const String appVersion = '1.0.0';

  static String copyrightText() =>
      '© ${DateTime.now().year} Code Orbit. All rights reserved.';

  // Navigation & Titles
  static const String navDashboard = 'Dashboard';
  static const String navHistory = 'History';
  static const String historyTitle = 'History';
  static const String navCollection = 'Collection';
  static const String navInsights = 'Insights';
  static const String navSettings = 'Settings';

  // Empty states
  static const String emptyDashboardTitle = 'No Practice Yet';
  static const String emptyDashboardMessage =
      'Your orbit begins today. Log your first solved problem to ignite your streak.';
  static const String emptyHistoryTitle = 'No Activities Logged';
  static const String emptyHistoryMessage =
      'Problems you solve across LeetCode, HackerRank, and more will appear here.';
  static const String emptySearchTitle = 'No Matching Problems';
  static const String emptySearchMessage =
      'Try adjusting your search keywords or filter criteria.';

  // Action buttons
  static const String logProblem = 'Log a Problem';
  static const String editProblem = 'Edit Activity';
  static const String saveChanges = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String backToDashboard = 'Back to Dashboard';
}
