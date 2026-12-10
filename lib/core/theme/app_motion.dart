import 'package:flutter/animation.dart';

class AppMotion {
  const AppMotion._();

  // Durations
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration medium = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration splash = Duration(milliseconds: 1410);

  // Exact Figma Prototype Motion Timings
  static const Duration launchHold = Duration(milliseconds: 100);
  static const Duration coldStartDissolve = Duration(milliseconds: 380);
  static const Duration cursorIgnitionHold = Duration(milliseconds: 80);
  static const Duration cursorIgnitionTransition = Duration(milliseconds: 420);
  static const Duration terminalBuildHold = Duration(milliseconds: 300);
  static const Duration terminalBuildTransition = Duration(milliseconds: 540);
  static const Duration logoEmergenceHold = Duration(milliseconds: 20);
  static const Duration logoEmergenceTransition = Duration(milliseconds: 1000);
  static const Duration titleRevealHold = Duration(milliseconds: 510);
  static const Duration titleRevealDissolve = Duration(milliseconds: 420);
  static const Duration logoReveal = Duration(milliseconds: 660);
  static const Duration logoPostHold = Duration(milliseconds: 380);
  static const Duration logoExitDissolve = Duration(milliseconds: 270);
  static const Duration onboardingDissolve = Duration(milliseconds: 220);
  static const Duration navDissolve = Duration(milliseconds: 250);
  static const Duration subTabDissolve = Duration(milliseconds: 200);
  static const Duration scrollToStones = Duration(milliseconds: 320);
  static const Duration pullRefreshEnter = Duration(milliseconds: 360);
  static const Duration syncRefreshEnter = Duration(milliseconds: 320);
  static const Duration pullLoaderStep = Duration(milliseconds: 310);
  static const Duration pullLoaderFinish = Duration(milliseconds: 240);
  static const Duration refreshPulseHold = Duration(milliseconds: 180);
  static const Duration refreshPulseTransition = Duration(milliseconds: 570);
  static const Duration refreshExit = Duration(milliseconds: 420);
  static const Duration skeletonEnter = Duration(milliseconds: 300);
  static const Duration skeletonInitialHold = Duration(milliseconds: 160);
  static const Duration skeletonPulseIn = Duration(milliseconds: 420);
  static const Duration skeletonHold = Duration(milliseconds: 300);
  static const Duration skeletonExit = Duration(milliseconds: 340);

  // Curves
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeIn = Curves.easeInCubic;
  static const Curve figmaEaseInOut = Curves.easeInOut;
  static const Curve figmaEaseOut = Curves.easeOut;
  static const Curve bounce = Curves.elasticOut;
  static const Curve spring = Curves.easeOutBack;
}
