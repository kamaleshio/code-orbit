# Flutter core rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# SQLite & Drift FFI
-keep class org.sqlite.** { *; }
-dontwarn org.sqlite.**

# Desugaring
-dontwarn java.time.**
