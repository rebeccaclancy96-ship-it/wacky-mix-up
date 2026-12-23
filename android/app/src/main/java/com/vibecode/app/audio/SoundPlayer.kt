package com.vibecode.app.audio

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import android.util.Log

class SoundPlayer(context: Context) {
    private val pool = SoundPool.Builder()
        .setMaxStreams(4)
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()

    private val ids: Map<String, Int> = listOf(
        "tap", "select", "bubble-pop", "bounce", "giggle", "dance", "nap", "feed", "wardrobe", "reward", "mix-start", "reveal",
    ).mapNotNull { name ->
        try {
            context.assets.openFd("sounds/$name.wav").use { name to pool.load(it, 1) }
        } catch (e: Exception) {
            Log.w("Sound", "missing $name", e)
            null
        }
    }.toMap()

    fun play(name: String) {
        ids[name]?.let { pool.play(it, 0.5f, 0.5f, 1, 0, 1f) }
    }

    fun release() = pool.release()
}
