import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Add the Google services Gradle plugin
    id("com.google.gms.google-services")
    // Add the Crashlytics Gradle plugin
    id("com.google.firebase.crashlytics")
}


// The upload keystore is never in the repository (P2.8): CI writes
// `android/key.properties` from secrets before building. Without it a local
// release build keeps the debug key, exactly as it did before.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // The Kotlin package stays `com.bkdash.tanks.staff`; the flavors below only
    // suffix the application id, which is what a device installs side by side.
    namespace = "com.bkdash.tanks.staff"
    // Pinned, not inherited from the Flutter SDK: an SDK bump then changes one
    // line on purpose instead of silently changing the Android target.
    // Flutter 3.47.9 defaults are 36 / 24 / 36.
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.bkdash.tanks.staff"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // AGP keeps generated resource values off by default; the flavors below
    // use `resValue` to give each build its own launcher name.
    buildFeatures {
        resValues = true
    }

    // One dimension: the deployment this build talks to. Every build must name
    // a flavor (`flutter build apk --flavor dev --dart-define-from-file=config/dev.json`),
    // so no artefact can exist without knowing its environment.
    flavorDimensions += "environment"

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Bkdash Staff Dev")
            manifestPlaceholders["appLinkHost"] = "dev.bkdash.example"
        }
        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "Bkdash Staff Staging")
            manifestPlaceholders["appLinkHost"] = "staging.bkdash.example"
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "Bkdash Staff")
            manifestPlaceholders["appLinkHost"] = "bkdash.example"
        }
    }


    // A signed release is the only artefact that ships (ADR-006). The fallback
    // to the debug key keeps `flutter run --release` working on a laptop that
    // has no secret, and CI fails the release job when the secret is missing.
    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8 and resource shrinking (P2.8): the release shell is what ships,
            // so it is the one that must be measured. Flutter's engine and the
            // Firebase consumer rules carry their own keep rules.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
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
    // local_auth (S0.3) requires the activity's launch theme to inherit from
    // Theme.AppCompat; the plugin itself only brings biometric/fragment.
    implementation("androidx.appcompat:appcompat:1.8.0")

    // Import the Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:35.3.0"))

    // Firebase Crashlytics for P2.7
    implementation("com.google.firebase:firebase-crashlytics")
    implementation("com.google.firebase:firebase-analytics")

    // Firebase Cloud Messaging for P0.7
    implementation("com.google.firebase:firebase-messaging")
}

// A bare `flutter run` asks Gradle for `assembleDebug`, but every variant
// belongs to a flavor, so that task produces no APK and Flutter reports a
// misleading "Gradle build failed to produce an .apk file". Fail with the
// command to use instead.
gradle.taskGraph.whenReady {
    val unflavored = allTasks.any {
        it.name == "assembleDebug" || it.name == "assembleProfile" || it.name == "assembleRelease"
    }
    if (unflavored) {
        throw GradleException(
            "Unflavored builds are not supported: this app has product flavors. " +
                "From apps/staff run `.\\run.cmd` for the USB phone, or " +
                "`flutter run --flavor dev --dart-define-from-file=../../config/dev-device.json`."
        )
    }
}
