# ✅ Règles ProGuard pour Flutter et les plugins utilisés

# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Dio HTTP client
-keep class dio.** { *; }
-keep class retrofit2.** { *; }
-keep class okhttp3.** { *; }
-keep class okio.** { *; }

# Flutter Secure Storage
-keep class com.it_nomads.fluttersecurestorage.** { *; }

# Geolocator
-keep class com.baseflow.geolocator.** { *; }

# Camera
-keep class io.flutter.plugins.camera.** { *; }

# Image Picker
-keep class io.flutter.plugins.imagepicker.** { *; }

# Connectivity Plus
-keep class dev.fluttercommunity.plus.connectivity.** { *; }

# Permission Handler
-keep class com.baseflow.permissionhandler.** { *; }

# Shared Preferences
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# SQLite
-keep class com.tekartik.sqflite.** { *; }

# Path Provider
-keep class io.flutter.plugins.pathprovider.** { *; }

# Signature
-keep class io.flutter.plugins.signature.** { *; }

# Crypto
-keep class pointycastle.** { *; }

# Charts
-keep class com.github.mikephil.charting.** { *; }

# UUID
-keep class com.github.dart_lang.uuid.** { *; }

# Logger
-keep class logger.** { *; }

# Règles générales pour éviter l'obfuscation des classes importantes
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Règles pour les classes de modèles (JSON serialization)
-keep class * implements android.os.Parcelable {
  public static final android.os.Parcelable$Creator *;
}

# Règles pour les enums
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Règles pour éviter les warnings
-dontwarn okio.**
-dontwarn retrofit2.**
-dontwarn org.conscrypt.**
-dontwarn org.bouncycastle.**
-dontwarn org.openjsse.**