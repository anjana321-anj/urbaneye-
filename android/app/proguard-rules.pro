# ML Kit scripts the app does not use (only Latin and Devanagari are bundled)
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
# Only needed for Firebase-hosted models; firebase-iid is excluded in build.gradle.kts
-dontwarn com.google.firebase.iid.FirebaseInstanceId
