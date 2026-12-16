# Preserve generic signatures, annotations, and stack trace line numbers for R8, Crashlytics, and Gson.
-keepattributes Signature, InnerClasses, EnclosingMethod, *Annotation*, SourceFile, LineNumberTable

# Required for flutter_local_notifications (Gson TypeToken reflection used by scheduled alarms & boot receiver).
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Keep AlNetto Glance widget classes and state/presentation models used via widget callbacks.
-keep class dev.tommasoscalici.alnetto.widget.** { *; }
