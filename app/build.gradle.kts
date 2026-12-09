plugins { id("com.android.application") }

android {
    namespace = "com.sushil.simplecamera"
    compileSdk = 36
    defaultConfig {
        applicationId = "com.sushil.simplecamera"
        minSdk = 29
        targetSdk = 36
        versionCode = 1
        versionName = "1.0.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}