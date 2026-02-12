plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("com.google.gms.google-services")  // Removed version here (gets it from project-level)
}

android {
    namespace = "com.example.agromarket_advisory_app"
    compileSdk = 34  // Changed from flutter.compileSdkVersion to explicit value

    defaultConfig {
        applicationId = "com.example.agromarket_advisory_app"
        minSdk = 21  // Changed from flutter.minSdkVersion to explicit value
        targetSdk = 34
        versionCode = 1  // Explicit value recommended
        versionName = "1.0.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.16.0"))  // Updated from 33.5.0
    implementation("com.google.firebase:firebase-analytics-ktx")  // Added -ktx suffix
    implementation("com.google.firebase:firebase-auth-ktx")
    implementation("com.google.firebase:firebase-firestore-ktx")
    implementation("com.google.firebase:firebase-storage-ktx")
    implementation("androidx.core:core-ktx:1.12.0")
}

flutter {
    source = "../.."
}