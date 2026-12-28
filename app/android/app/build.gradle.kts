import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// KIROKU_KEY is the path of a properties file with storeFile, keyAlias and password.
val key = System.getenv("KIROKU_KEY")?.let { path -> Properties().apply { file(path).inputStream().use { load(it) } } }

android {
    namespace = "cloud.rahulsharma.kiroku"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "cloud.rahulsharma.kiroku"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        ndk {
            // 64-bit phones. Debug builds also run on the emulator.
            val release = gradle.startParameter.taskNames.any { it.contains("Release") }
            abiFilters.clear()
            abiFilters += if (release) listOf("arm64-v8a") else listOf("arm64-v8a", "x86_64")
        }
        externalNativeBuild {
            // Always optimised: a debug build of the summary engine is unusably slow.
            cmake { arguments += "-DCMAKE_BUILD_TYPE=Release"; targets += "kiroku_llm" }
        }
    }

    externalNativeBuild {
        cmake { path = file("src/main/cpp/CMakeLists.txt"); version = "3.22.1" }
    }

    if (key != null) {
        signingConfigs.create("release") {
            storeFile = file(key.getProperty("storeFile"))
            storePassword = key.getProperty("password")
            keyAlias = key.getProperty("keyAlias")
            keyPassword = key.getProperty("password")
        }
    }

    buildTypes {
        release {
            // Without the release key, signed with the debug key: enough to install by hand.
            signingConfig = signingConfigs.getByName(if (key != null) "release" else "debug")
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
