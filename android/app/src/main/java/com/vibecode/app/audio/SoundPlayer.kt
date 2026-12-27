package com.vibecode.app.audio

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.SoundPool
import android.util.Log

class SoundPlayer(private val context: Context) {
    private var music: MediaPlayer? = null

    /** Loops the background tune, leaving alone anything the family is already listening to. */
    fun setMusic(playing: Boolean) {
        if (!playing) {
            music?.takeIf { it.isPlaying }?.pause()
            return
        }
        val player = music ?: load() ?: return
        music = player
        val audio = context.getSystemService(AudioManager::class.java)
        if (!player.isPlaying && !audio.isMusicActive) {
            player.start()
            Log.i("Sound", "background music started")
        }
    }

    private fun load(): MediaPlayer? = try {
        MediaPlayer().apply {
            setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build(),
            )
            context.assets.openFd("sounds/music.ogg").use { setDataSource(it.fileDescriptor, it.startOffset, it.length) }
            isLooping = true
            setVolume(0.3f, 0.3f)
            prepare()
        }
    } catch (e: Exception) {
        Log.e("Sound", "background music could not be loaded", e)
        null
    }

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

    fun release() {
        music?.release()
        music = null
        pool.release()
    }
}
