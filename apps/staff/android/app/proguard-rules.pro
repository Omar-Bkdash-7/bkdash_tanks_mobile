# R8 keep rules for the release shell (P2.8).
# Flutter publishes its own consumer rules; these cover the reflective edges
# this app adds and keep stack traces readable for Crashlytics.

-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Crashlytics reads the exception message and frame names through reflection.
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
