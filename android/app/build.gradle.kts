import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signature release : seulement si android/key.properties existe (D-33). Ce fichier et les keystores
// restent hors du dépôt (android/.gitignore). Sans lui, la release est signée avec la clé de débogage.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val signatureReleasePresente = keystorePropertiesFile.exists()
if (signatureReleasePresente) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.xnovasystems.pharmaniamey"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        // Requis par flutter_local_notifications (planification compatible avec les anciens Android).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    signingConfigs {
        if (signatureReleasePresente) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    defaultConfig {
        applicationId = "com.xnovasystems.pharmaniamey"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Lus depuis pubspec.yaml (version: 1.0.0+3).
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = if (signatureReleasePresente) {
                signingConfigs.getByName("release")
            } else {
                logger.warn(
                    "Pharma Niamey : android/key.properties absent, la release est signée avec la clé de débogage. " +
                        "Ne pas publier cet APK."
                )
                signingConfigs.getByName("debug")
            }
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Gardée tant que values/styles.xml (lot C) hérite de Theme.MaterialComponents (D-33).
    implementation("com.google.android.material:material:1.11.0")
}

flutter {
    source = "../.."
}
