import 'package:flutter/material.dart';
import 'package:codeorbit/core/theme/app_colors.dart';

enum ProblemDifficulty {
  easy('Easy', AppColors.easy),
  medium('Medium', AppColors.medium),
  hard('Hard', AppColors.hard);

  const ProblemDifficulty(this.displayName, this.color);

  final String displayName;
  final Color color;

  static ProblemDifficulty fromString(String value) {
    return ProblemDifficulty.values.firstWhere(
      (d) =>
          d.name.toLowerCase() == value.toLowerCase() ||
          d.displayName.toLowerCase() == value.toLowerCase(),
      orElse: () => ProblemDifficulty.medium,
    );
  }
}
