# Flutter core rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.codeorbit.app.** { *; }

# SQLite & Drift FFI
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# Desugaring
-dontwarn java.time.**

# Play Core & Window Extensions
-dontwarn com.google.android.play.core.**
-dontwarn androidx.window.extensions.**
-dontwarn androidx.window.sidecar.**

# InAppWebView & WorkManager
-keep class com.pichillilorenzo.flutter_inappwebview_android.** { *; }
-dontwarn com.pichillilorenzo.flutter_inappwebview_android.**
-keep class dev.fluttercommunity.workmanager.** { *; }
