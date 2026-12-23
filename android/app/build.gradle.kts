plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
}

// App config from android/.env and android/.env.managed (Vibecode writes the managed file;
// its keys win). Every KEY=value line becomes a BuildConfig.KEY string; read them through AppConfig.
val appConfigDefaults = listOf("ANDROID_PROJECT_NAME", "ANDROID_VIBECODE_PROJECT_ID", "ANDROID_BASE_URL", "ANDROID_BACKEND_URL")
val appConfig: Map<String, String> = buildMap {
    appConfigDefaults.forEach { put(it, "") }
    listOf(".env", ".env.managed").forEach { name ->
        val file = rootProject.layout.projectDirectory.file(name)
        val text = providers.fileContents(file).asText.orNull ?: return@forEach
        text.lineSequence()
            .map { it.trim() }
            .filter { it.isNotEmpty() && !it.startsWith("#") && it.contains("=") }
            .forEach { line ->
                val key = line.substringBefore("=").trim().removePrefix("export ").trim()
                val value = line.substringAfter("=").trim().removeSurrounding("\"").removeSurrounding("'")
                if (Regex("[A-Z_][A-Z0-9_]*").matches(key)) put(key, value)
            }
    }
}

android {
    namespace = "com.vibecode.app"
    compileSdk = 36

    defaultConfig {
        // Vibecode stamps the app's own id here when the project is created. Keep it a valid Java package name.
        applicationId = "com.vibecodeapp.app_dzyq2m8q59th"
        minSdk = 26
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"

        appConfig.forEach { (key, value) ->
            val literal = value.replace("\\", "\\\\").replace("\"", "\\\"")
            buildConfigField("String", key, "\"$literal\"")
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        compose = true
        buildConfig = true
    }
}

dependencies {
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.lifecycle.runtime.compose)
    implementation(libs.androidx.lifecycle.viewmodel.compose)
    implementation(libs.androidx.navigation.compose)

    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.compose.ui)
    implementation(libs.androidx.compose.ui.graphics)
    implementation(libs.androidx.compose.ui.tooling.preview)
    implementation(libs.androidx.compose.material3)
    implementation(libs.androidx.compose.material.icons.core)
    implementation(libs.androidx.compose.material.icons.extended)
    debugImplementation(libs.androidx.compose.ui.tooling)
}
