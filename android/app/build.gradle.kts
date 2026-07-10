plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.vetcompagnon.mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.vetcompagnon.mobile"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["app_name"] = "VetCompagnon"
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // --- Résolution des conflits d'assets dupliqués ---
    // OneSignal (com.onesignal:core) embarque OkHttp en interne qui fournit le
    // fichier `assets/PublicSuffixDatabase.list`. Si une autre dépendance
    // (ex. Dio via son engine natif, ou une autre lib réseau) apporte aussi
    // ce fichier, la tâche mergeDebugAssets échoue avec :
    //   "Zip file already contains entry: assets/PublicSuffixDatabase.list"
    // On indique à l'AGP de ne garder que la première occurrence.
    packaging {
        resources {
            pickFirsts.addAll(listOf(
                "assets/PublicSuffixDatabase.list",
                "META-INF/INDEX.LIST",
                "META-INF/io.netty.versions.properties",
            ))
        }
        jniLibs {
            pickFirsts.add("**/libonesignal-messaging.so")
        }
    }
}

flutter {
    source = "../.."
}
