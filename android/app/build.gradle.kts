import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing credentials live in android/keystore.properties (git-ignored),
// with the keys storeFile, storePassword, keyAlias and keyPassword.
val keystorePropertiesFile = rootProject.file("keystore.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}
val signingKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
val hasReleaseSigning = signingKeys.all { !keystoreProperties.getProperty(it).isNullOrBlank() }
// Escape hatch for local release builds without a keystore: -PallowDebugSigning
val allowDebugSigning = project.hasProperty("allowDebugSigning")

android {
    namespace = "com.davideccia.myvehicles"
    // flutter_local_notifications needs compileSdk 37.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required by flutter_local_notifications (scheduled notifications).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.davideccia.myvehicles"
        minSdk = 35
        targetSdk = 36
        // From pubspec.yaml `version: name+code`.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-debug"
        }
        release {
            signingConfig = when {
                hasReleaseSigning -> signingConfigs.getByName("release")
                allowDebugSigning -> signingConfigs.getByName("debug")
                else -> null
            }
        }
    }
}

// Fail release builds loudly when no keystore is configured, but only when a
// release task actually runs, so debug builds and `flutter test` never need it.
gradle.taskGraph.whenReady {
    val buildsRelease = allTasks.any { task ->
        task.project == project && task.name.contains("Release") &&
            (task.name.startsWith("assemble") || task.name.startsWith("bundle") ||
                task.name.startsWith("package") || task.name.startsWith("sign"))
    }
    if (buildsRelease && !hasReleaseSigning && !allowDebugSigning) {
        val missing = signingKeys.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
        throw GradleException(
            "Release signing is not configured: " +
                (if (keystorePropertiesFile.exists()) {
                    "${keystorePropertiesFile.path} is missing ${missing.joinToString()}."
                } else {
                    "${keystorePropertiesFile.path} not found."
                }) +
                " Create it with storeFile, storePassword, keyAlias and keyPassword " +
                "(storeFile relative to android/), or pass -PallowDebugSigning to sign with the debug key."
        )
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
