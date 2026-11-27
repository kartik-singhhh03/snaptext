import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// AdMob App ID for AndroidManifest APPLICATION_ID (not a secret).
// Debug always uses Google's sample App ID. Release reads android/ads.properties.
val googleSampleAdmobAppId = "ca-app-pub-3940256099942544~3347511713"
val adsProperties = Properties()
val adsPropertiesFile = rootProject.file("ads.properties")
val hasAdsProperties = adsPropertiesFile.exists()
if (hasAdsProperties) {
    adsProperties.load(FileInputStream(adsPropertiesFile))
}
val releaseAdmobAppId = (adsProperties["admobAppId"] as String?)?.trim().orEmpty()
val releaseAdmobAppIdIsSample =
    releaseAdmobAppId.contains("3940256099942544")
val effectiveReleaseAdmobAppId =
    if (releaseAdmobAppId.isNotEmpty() && !releaseAdmobAppIdIsSample) {
        releaseAdmobAppId
    } else {
        // Compile-safe placeholder only. Dart-side ads stay disabled without
        // real --dart-define production IDs. Do not ship this to Play with ads.
        googleSampleAdmobAppId
    }

android {
    namespace = "com.snaptext.snaptext"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.snaptext.snaptext"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = googleSampleAdmobAppId
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            manifestPlaceholders["admobAppId"] = googleSampleAdmobAppId
        }
        release {
            // Production releases require android/key.properties + upload keystore.
            // Do not fall back to debug signing for Play Store artifacts.
            if (hasReleaseKeystore) {
                signingConfig = signingConfigs.getByName("release")
            }
            manifestPlaceholders["admobAppId"] = effectiveReleaseAdmobAppId
            // Keep Flutter/AGP minify defaults; supply minimal ML Kit dontwarn/keep rules.
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.google.mlkit:text-recognition-devanagari:16.0.1")
}

gradle.taskGraph.whenReady {
    val runningRelease = allTasks.any { task ->
        val n = task.name
        n.contains("Release", ignoreCase = false) &&
            (n.startsWith("assemble") ||
                n.startsWith("bundle") ||
                n.contains("minify") ||
                n.contains("package") ||
                n.contains("shrink"))
    }
    if (runningRelease && !hasReleaseKeystore) {
        throw GradleException(
            "Release signing is not configured. Create an upload keystore, " +
                "copy android/key.properties.example to android/key.properties, " +
                "and fill in local values. See docs/RELEASE_SIGNING_GUIDE.md. " +
                "Debug signing will not be used for release artifacts.",
        )
    }
}
