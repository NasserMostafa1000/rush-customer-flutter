import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Maps key stays out of the repo: put GOOGLE_MAPS_API_KEY in the git-ignored
// android/maps.properties (Flutter rewrites local.properties, so don't use that),
// or pass it as an environment variable / -PGOOGLE_MAPS_API_KEY on CI.
val mapsProps = Properties().apply {
    val file = rootProject.file("maps.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val googleMapsApiKey: String =
    (findProperty("GOOGLE_MAPS_API_KEY") as String?)
        ?: mapsProps.getProperty("GOOGLE_MAPS_API_KEY")
        ?: System.getenv("GOOGLE_MAPS_API_KEY")
        ?: ""
if (googleMapsApiKey.isBlank()) {
    throw GradleException(
        "GOOGLE_MAPS_API_KEY is missing. Add it to android/maps.properties before building.",
    )
}

android {
    namespace = "ae.rush.rush_customer"
    compileSdk = 37
    ndkVersion = "28.2.13676358"

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "ae.rush.rush_customer"
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = 37
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["GOOGLE_MAPS_API_KEY"] = googleMapsApiKey
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    // Stripe PaymentSheet needs MaterialComponents themes.
    implementation("com.google.android.material:material:1.12.0")
}
