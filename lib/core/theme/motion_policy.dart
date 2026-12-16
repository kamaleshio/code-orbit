import 'package:codeorbit/core/services/user_profile_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Unified motion policy honored by every continuous orbital animation,
/// particle burst, shimmer, and page/sheet transition.
///
/// Honors both the persisted user preference (`userProfileProvider.reduceMotion`)
/// and the OS accessibility setting (`MediaQuery.disableAnimations`).
@immutable
class MotionPolicy {
  const MotionPolicy({
    required this.reduced,
    this.fadeDuration = const Duration(milliseconds: 180),
  });

  /// Resolves motion policy safely from either an ancestor [MotionPolicyScope]
  /// or [MediaQuery.maybeDisableAnimationsOf], working with or without `ProviderScope`.
  factory MotionPolicy.resolve(BuildContext context) {
    final scoped = MotionPolicyScope.maybeOf(context);
    final platformReduce = MediaQuery.maybeDisableAnimationsOf(context) ??
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures
            .disableAnimations;
    return MotionPolicy(reduced: (scoped?.reduced ?? false) || platformReduce);
  }

  factory MotionPolicy.of(BuildContext context, WidgetRef ref) {
    final userReduce =
        ref.watch(userProfileProvider.select((p) => p.reduceMotion));
    final platformReduce = MediaQuery.maybeDisableAnimationsOf(context) ??
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures
            .disableAnimations;
    return MotionPolicy(reduced: userReduce || platformReduce);
  }

  final bool reduced;
  final Duration fadeDuration;

  bool get allowContinuousAnimation => !reduced;
  bool get allowParticles => !reduced;

  Duration resolveDuration(Duration normal) => reduced ? Duration.zero : normal;

  @override
  bool operator ==(Object other) =>
      other is MotionPolicy &&
      other.reduced == reduced &&
      other.fadeDuration == fadeDuration;

  @override
  int get hashCode => Object.hash(reduced, fadeDuration);
}

class MotionPolicyScope extends InheritedWidget {
  const MotionPolicyScope({
    super.key,
    required this.policy,
    required super.child,
  });

  final MotionPolicy policy;

  static MotionPolicy? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<MotionPolicyScope>()
        ?.policy;
  }

  @override
  bool updateShouldNotify(MotionPolicyScope oldWidget) =>
      oldWidget.policy != policy;
}

final motionPolicyProvider = Provider<MotionPolicy>((ref) {
  final userReduce =
      ref.watch(userProfileProvider.select((p) => p.reduceMotion));
  final platformReduce = WidgetsBinding
      .instance.platformDispatcher.accessibilityFeatures.disableAnimations;
  return MotionPolicy(reduced: userReduce || platformReduce);
});
