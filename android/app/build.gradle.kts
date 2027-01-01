// The owner's signing key is never in this repository. Without it the build becomes
// "Dear Day Test", a separate app that cannot replace or mix with the real one.
val signingFile = System.getenv("DEAR_DAY_KEYSTORE")?.takeIf { file(it).exists() }

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.dearday.dear_day"
    compileSdk = maxOf(37, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.dearday.dear_day"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "app_name", if (signingFile == null) "Dear Day Test" else "Dear Day")
        if (signingFile == null) applicationIdSuffix = ".test"
    }

    packaging {
        jniLibs {
            // The photo model is called directly. The bridge for Java is not needed.
            excludes += "**/libonnxruntime4j_jni.so"
            // Kept compressed in the APK. Uncompressed for three kinds of processor it would be twice as large.
            useLegacyPackaging = true
        }
    }

    buildFeatures {
        resValues = true
    }

    signingConfigs {
        if (signingFile != null) {
            create("owner") {
                storeFile = file(signingFile)
                storePassword = System.getenv("DEAR_DAY_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("DEAR_DAY_KEY_ALIAS")
                keyPassword = System.getenv("DEAR_DAY_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (signingFile == null) "debug" else "owner")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Runs the photo model on the device. It stays at this version: official builds from 1.29 on send data about their use.
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.28.0")
}

flutter {
    source = "../.."
}
