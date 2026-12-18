import java.io.FileInputStream
import java.nio.file.Files
import java.nio.file.StandardCopyOption
import java.util.Properties


plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}


val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}


// Android configuration using AGP 9+
//extensions.configure<com.android.build.api.dsl.ApplicationExtension>("android") {
android {

    buildFeatures {
        resValues = true
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = file("upload-keystore.jks")
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    compileSdk = 37
    namespace = "com.vicyos.music"
//    compileSdk = flutter.compileSdkVersion


    // Go to this folder:
    // C:\Users\Ghost\AppData\Local\Android\Sdk\ndk
    // Get the name of the folder and use it as the default ndkVersion
    ndkVersion = "30.0.16248370"
    // ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_21
        targetCompatibility = JavaVersion.VERSION_21
    }

    defaultConfig {
        applicationId = "com.vicyos.music"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {

            optimization {
                enable = true
            }

            signingConfig = signingConfigs.getByName("release")
        }
    }

}


kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21
    }
}


flutter {
    source = "../.."
}


dependencies {
    // Force Google Play Billing version to 9.1.0 to fix Google Play Console requirements
    implementation("com.android.billingclient:billing:9.1.0")

    implementation("androidx.documentfile:documentfile:1.1.0")
}


// Rename APK after build

afterEvaluate {

    tasks.matching {
        it.name == "assembleRelease"
    }.configureEach {

        doLast {

            val outDir = File(
                rootProject.projectDir.parentFile,
                "build/app/outputs/flutter-apk"
            )

            val original = File(outDir, "app-release.apk")

            if (original.exists()) {

                val version =
                    android.defaultConfig.versionName
                        ?.split("+")
                        ?.get(0)
                        ?: "unknown"

                val newName =
                    "vicyos_music_app_v${version}_release-universal.apk"

                val destination = File(outDir, newName)

                Files.copy(
                    original.toPath(),
                    destination.toPath(),
                    StandardCopyOption.REPLACE_EXISTING
                )

                val sizeMB =
                    destination.length() / (1024 * 1024.0)

                println(
                    "√ Built ${destination.path} (${String.format("%.1f MB", sizeMB)})\n"
                )

            } else {
                println("APK not found at: ${original.path}")
            }
        }
    }
}