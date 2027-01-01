# flutter_local_notifications y receivers de AlarmManager
-keep class com.dexterous.** { *; }
-keep class com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver { *; }
-keep class com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver { *; }
-keep class com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver { *; }

# Gson / TypeToken (serialización interna de notificaciones programadas)
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep public class * implements java.lang.reflect.Type

# SQLite / bindings nativos JNI
-keep class org.sqlite.** { *; }
-keep class eu.simonbinder.** { *; }
-keep class com.github.simolus3.** { *; }
-dontwarn org.sqlite.**
