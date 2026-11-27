# SnapText — minimal R8 rules for Google ML Kit Text Recognition plugin.
# The Flutter plugin references Chinese/Japanese/Korean option classes even when
# those models are not packaged. Dontwarn avoids false-missing-class failures.
# Do not strip Latin/Devanagari recognizer entry points.

-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
