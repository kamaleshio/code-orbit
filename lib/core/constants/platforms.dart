import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';

enum CodingPlatform {
  leetCode('LeetCode', AppColors.leetCode),
  hackerRank('HackerRank', AppColors.hackerRank),
  codeforces('Codeforces', AppColors.codeforces),
  codeChef('CodeChef', AppColors.codeChef),
  geeksForGeeks('GeeksforGeeks', AppColors.geeksForGeeks),
  other('Other', AppColors.otherPlatform);

  const CodingPlatform(this.displayName, this.color);

  final String displayName;
  final Color color;

  static CodingPlatform fromString(String value) {
    return CodingPlatform.values.firstWhere(
      (p) =>
          p.name.toLowerCase() == value.toLowerCase() ||
          p.displayName.toLowerCase() == value.toLowerCase(),
      orElse: () => CodingPlatform.other,
    );
  }
}
