# Flutter & Firebase ProGuard / R8 keep rules
-keepattributes *Annotation*
-keepclassmembers class * {
    @androidx.annotation.Keep <fields>;
    @androidx.annotation.Keep <methods>;
}
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**

