-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Keep ML Kit translation & core classes from being stripped by R8
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**

# Keep Flutter plugin registrants & reflection-loaded classes
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }
-keep class com.google.mlkit.nl.translate.** { *; }