plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.ecommerce_app"
    compileSdk = 36  // ← Change this
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.ecommerce_app"
        minSdk = flutter.minSdkVersion  // ← Change this
        targetSdk = 34  // ← Change this
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        multiDexEnabled = true  // ← ADD THIS LINE
    }

    buildTypes {
        release {
            isMinifyEnabled = false  // ← ADD THIS
            isShrinkResources = false  // ← ADD THIS
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

// ADD THIS AT THE BOTTOM:
dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}
