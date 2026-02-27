# JPush
-dontwarn cn.jpush.**
-keep class cn.jpush.** { *; }
-dontwarn cn.jiguang.**
-keep class cn.jiguang.** { *; }

# Huawei HMS
-dontwarn com.huawei.**
-keep class com.huawei.** { *; }

# FCM
-dontwarn com.google.firebase.**
-keep class com.google.firebase.** { *; }

# Flutter BackEvent
-dontwarn android.window.BackEvent%
-keep class android.window.BackEvent { *; }
-keep class android.window.** { *; }
