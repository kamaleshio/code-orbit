import 'dart:io';

import 'package:codeorbit/core/utils/friday_guard.dart';

void main(List<String> args) {
  String? overrideReason;

  for (final arg in args) {
    if (arg.startsWith('--reason=')) {
      overrideReason = arg.substring('--reason='.length);
    }
  }

  overrideReason ??= Platform.environment['FRIDAY_OVERRIDE_REASON'];

  const guard = FridayGuard();
  final result = guard.checkDeploy(overrideReason: overrideReason);

  if (result.isAllowed) {
    stdout.writeln('SUCCESS: ${result.reason}');
    exit(0);
  } else {
    stderr.writeln('ERROR: ${result.reason}');
    exit(1);
  }
}
