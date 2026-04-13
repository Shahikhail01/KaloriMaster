# Flutter and Dart
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.google.android.material.** { *; }

# Preserve line numbers for debugging
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Firebase
-keepclassmembers class com.google.firebase.** { *; }
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-keep class * extends com.google.firebase.database.DatabaseReference { *; }

# Hive
-keep class com.google.protobuf.** { *; }
-keep class hive.** { *; }
-dontwarn hive.**

# Dio
-keepclasseswithmembernames class * {
    native <methods>;
}
-keep class dio.** { *; }
-dontwarn dio.**

# Connectivity Plus
-keep class com.baseflow.permissionhandler.** { *; }
-dontwarn com.baseflow.permissionhandler.**

# Go Router
-keep class go_router.** { *; }

# General obfuscation settings
-allowaccessmodification
-repackageclasses
-optimizations !code/simplification/string
