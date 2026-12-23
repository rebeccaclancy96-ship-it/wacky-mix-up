package com.vibecode.app.ui.components

import android.content.Context
import android.graphics.BitmapFactory
import android.util.Log
import android.util.LruCache
import androidx.compose.foundation.Image
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.FilterQuality
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext

private val cache = object : LruCache<String, ImageBitmap>((Runtime.getRuntime().maxMemory() / 4).toInt()) {
    override fun sizeOf(key: String, value: ImageBitmap) = value.width * value.height * 4
}

/** Decodes a bundled picture, shrinking it when only a small version is needed. */
private fun loadArt(context: Context, name: String, maxPx: Int): ImageBitmap? {
    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    return try {
        val path = "img/$name.webp"
        context.assets.open(path).use { BitmapFactory.decodeStream(it, null, bounds) }
        var sample = 1
        while (maxPx > 0 && maxOf(bounds.outWidth, bounds.outHeight) / (sample * 2) >= maxPx) sample *= 2
        val key = "$name@$sample"
        cache.get(key) ?: context.assets.open(path).use {
            BitmapFactory.decodeStream(it, null, BitmapFactory.Options().apply { inSampleSize = sample })
        }?.asImageBitmap()?.also { cache.put(key, it) }
    } catch (e: Exception) {
        Log.e("Art", "missing picture $name", e)
        null
    }
}

@Composable
fun rememberArt(name: String, maxPx: Int = 0): ImageBitmap? {
    val context = LocalContext.current
    return remember(name, maxPx) { loadArt(context, name, maxPx) }
}

@Composable
fun Art(
    name: String,
    modifier: Modifier = Modifier,
    description: String? = null,
    scale: ContentScale = ContentScale.Fit,
    maxPx: Int = 0,
    alignment: Alignment = Alignment.Center,
) {
    val bitmap = rememberArt(name, maxPx) ?: return
    Image(
        bitmap = bitmap,
        contentDescription = description,
        modifier = modifier,
        contentScale = scale,
        alignment = alignment,
        filterQuality = FilterQuality.Medium,
    )
}
