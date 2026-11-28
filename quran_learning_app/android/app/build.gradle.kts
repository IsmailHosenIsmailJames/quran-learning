import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.ismail_hosen_james.quran_learning"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.ismail_hosen_james.quran_learning"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            val keyConfig: com.android.build.api.dsl.ApkSigningConfig.() -> Unit = {
                keyAlias = keystoreProperties["keyAlias"] as? String ?: ""
                keyPassword = keystoreProperties["keyPassword"] as? String ?: ""
                storeFile = keystoreProperties["storeFile"]?.let {
                    val f = file(it)
                    if (f.exists()) f else rootProject.file(it)
                }
                storePassword = keystoreProperties["storePassword"] as? String ?: ""
            }
            create("release", keyConfig)
            getByName("debug", keyConfig)
        }
    }

    buildTypes {
        val appSigningConfig =
            signingConfigs.findByName("release") ?: signingConfigs.findByName("debug")

        getByName("debug") {
            if (appSigningConfig != null) {
                signingConfig = appSigningConfig
            }
        }
        getByName("release") {
            if (appSigningConfig != null) {
                signingConfig = appSigningConfig
            }
        }
        maybeCreate("profile").apply {
            initWith(getByName("release"))
            matchingFallbacks += listOf("release")
            if (appSigningConfig != null) {
                signingConfig = appSigningConfig
            }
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
