# SnapText — R8 rules for AGP 9 / R8 full mode (strictFullModeForKeepRules).
#
# Play Internal Testing (Samsung M53) showed ContentProvider init crashes
# before Flutter MainActivity. Two R8 issues were confirmed:
#
# 1) ML Kit DI
#    Unable to get provider MlKitInitProvider
#    Unsatisfied dependency for zzo → ExecutorSelector (obfuscated p80)
#    Cause: reflective ComponentRegistrar / ML Kit common DI stripped.
#
# 2) WorkManager / Room (pulled in by ads / Play libraries)
#    Unable to get provider InitializationProvider
#    Failed to create an instance of androidx.work.impl.WorkDatabase
#    Cause: AGP 9 no longer keeps no-arg constructors for class-only keep
#    rules; Room creates WorkDatabase_Impl via reflection.
#
# Minify/shrink stay enabled. Do not broaden to all Google packages.

# --- ML Kit Text Recognition (Latin + Devanagari) / Document Scanner ---
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

-keep class * implements com.google.firebase.components.ComponentRegistrar {
  <init>();
}

-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }

# --- WorkManager Room database (AGP 9 strict keep-rule constructors) ---
-keep class * extends androidx.room.RoomDatabase {
  <init>();
}

-keepattributes RuntimeVisibleAnnotations,AnnotationDefault,Signature,InnerClasses,EnclosingMethod
