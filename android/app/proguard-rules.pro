# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep Attributes
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes EnclosingMethod

# Local Auth
-keep class io.flutter.plugins.localauth.** { *; }
-keepnames class io.flutter.plugins.localauth.** { *; }
-dontwarn io.flutter.plugins.localauth.**
-keep class androidx.lifecycle.DefaultLifecycleObserver

# Google Play Services & Deferred Components
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

