import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ---------------------------------------------------------------------------
// Konstanta identitas aplikasi.
//
// applicationId (dan namespace) yang dipakai di Google Play TIDAK BOLEH
// diubah setelah aplikasi terbit. Karena itu semua nilainya ditulis di satu
// tempat agar tidak ada bagian lain yang memakai nama paket berbeda.
//
// Nama paket di bawah masih USULAN. Finalnya harus disepakati dengan dosen
// sebelum rilis, sebab setelah terbit APPLICATION ID tidak bisa lagi diganti.
// Lihat docs/android/RILIS_ANDROID.md.
// ---------------------------------------------------------------------------
val appNamespace = "io.github.bamsuti.bltddprioritas"
val appApplicationId = "io.github.bamsuti.bltddprioritas"
val appVersionName = "1.0.0"
val appVersionCode = 1

// Target SDK 36 adalah syarat Google Play untuk aplikasi baru mulai
// 31 Agustus 2026. Nilainya ditulis langsung (bukan memakai
// flutter.targetSdkVersion) supaya tidak ikut berubah diam-diam saat Flutter
// diperbarui.
val appCompileSdk = 36
val appTargetSdk = 36
// minSdk 24 (Android 7.0) adalah syarat minimum paket cloud_firestore yang
// dipakai. Flutter sendiri sudah memakai nilai yang sama, jadi tidak ada
// perangkat yang tertinggal dibanding Flutter bawaan.
val appMinSdk = 24

// Berkas penandatanganan rilis bersifat rahasia dan tidak boleh masuk
// repository. Bila android/key.properties tidak ada, build debug tetap jalan
// memakai kunci debug bawaan Flutter.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        load(FileInputStream(keystorePropertiesFile))
    }
}

android {
    namespace = appNamespace
    compileSdk = appCompileSdk
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = appApplicationId
        minSdk = appMinSdk
        targetSdk = appTargetSdk
        versionCode = appVersionCode
        versionName = appVersionName
    }

    signingConfigs {
        // Hanya dibuat bila android/key.properties benar-benar ada.
        if (keystorePropertiesFile.exists()) {
            create("rilis") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            // Id untuk build debug diberi akhiran ".debug" supaya build debug
            // dan build rilis bisa dipasang berdampingan di satu perangkat
            // tanpa saling menimpa. Id tanpa akhiran dipakai khusus untuk
            // rilis di Google Play.
            applicationIdSuffix = ".debug"
            signingConfig = signingConfigs.getByName("debug")
        }
        release {
            // Rilis memakai kunci dari key.properties bila tersedia. Tanpa
            // berkas itu, build rilis tetap bisa diuji memakai kunci debug.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("rilis")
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
