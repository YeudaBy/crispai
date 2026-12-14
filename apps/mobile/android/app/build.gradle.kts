import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing. `android/key.properties` is git-ignored: CI writes it from repository
// secrets (see .github/workflows/mobile-release.yml), and you can create it locally to sign a
// release build yourself. Without it, release builds fall back to the debug key so that
// `flutter run --release` keeps working; Google Play rejects those builds.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// Push notifications (Firebase Cloud Messaging). `android/app/google-services.json` is
// git-ignored: CI writes it from the ANDROID_GOOGLE_SERVICES_JSON secret, and you can download it
// from the Firebase console to build with push locally. Its client values become the string
// resources Firebase reads at startup (what the google-services Gradle plugin would generate),
// so the app needs no extra plugin. Without the file the app builds and runs without push.
fun firebaseResources(applicationId: String): Map<String, String> {
    val file = file("google-services.json")
    if (!file.exists()) return emptyMap()
    @Suppress("UNCHECKED_CAST")
    val json = groovy.json.JsonSlurper().parse(file) as Map<String, Any?>
    val project = json["project_info"] as Map<String, Any?>
    val clients = json["client"] as List<Map<String, Any?>>
    val client =
        clients.firstOrNull {
            val info = it["client_info"] as Map<String, Any?>
            val android = info["android_client_info"] as Map<String, Any?>
            android["package_name"] == applicationId
        } ?: throw GradleException("google-services.json has no client for $applicationId")
    val info = client["client_info"] as Map<String, Any?>
    val apiKey = (client["api_key"] as List<Map<String, Any?>>).first()["current_key"]
    return mapOf(
        "google_app_id" to info["mobilesdk_app_id"] as String,
        "google_api_key" to apiKey as String,
        "gcm_defaultSenderId" to project["project_number"] as String,
        "project_id" to project["project_id"] as String,
        "google_storage_bucket" to (project["storage_bucket"] as String? ?: ""),
    )
}

android {
    namespace = "com.yeudaby.crispai"
    // flutter_local_notifications and androidx.core 1.19 need API 37 to compile against.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    // The Firebase values above are added as generated string resources.
    buildFeatures { resValues = true }

    compileOptions {
        // flutter_local_notifications (cooking timer notifications) needs library desugaring.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.yeudaby.crispai"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        for ((name, value) in firebaseResources(applicationId!!)) {
            if (value.isNotEmpty()) resValue("string", name, value)
        }
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                if (keystorePropertiesFile.exists()) {
                    signingConfigs.getByName("release")
                } else {
                    signingConfigs.getByName("debug")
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

dependencies {
    // Google Play In-App Updates (see InAppUpdates.kt). 2.1.0 is required for targetSdk 34+.
    implementation("com.google.android.play:app-update:2.1.0")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
