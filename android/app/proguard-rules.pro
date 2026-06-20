# Magma Trails — keep rules for release builds.
# Flutter & embedding
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Play Core (some Flutter versions reference deferred-components classes
# even when we don't use them; without these rules R8 fails the release build).
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# WebView (used for Privacy Policy / Support pages)
-keep class android.webkit.** { *; }
-keepclassmembers class * extends android.webkit.WebView { *; }
-keepclassmembers class * extends android.webkit.WebChromeClient { *; }
-keepclassmembers class * extends android.webkit.WebViewClient { *; }

# Keep all annotations (used by some plugins via reflection).
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
