package com.vibecode.app

/**
 * Values from android/.env and android/.env.managed, baked in at build time.
 * Every KEY=value line in those files is a BuildConfig.KEY string.
 */
object AppConfig {
    val projectName: String get() = BuildConfig.ANDROID_PROJECT_NAME
    val projectId: String get() = BuildConfig.ANDROID_VIBECODE_PROJECT_ID

    /** The project's backend (backend/ in this workspace). Never hardcode localhost. */
    val backendUrl: String get() = BuildConfig.ANDROID_BACKEND_URL
}
