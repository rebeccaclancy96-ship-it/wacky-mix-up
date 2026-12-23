package com.vibecode.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.unit.dp
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Lime
import com.vibecode.app.ui.theme.Magenta
import com.vibecode.app.ui.theme.Orange
import com.vibecode.app.ui.theme.Sky
import com.vibecode.app.ui.theme.Sun
import kotlin.math.sin
import kotlin.random.Random

private class Piece(val x: Float, val speed: Float, val size: Float, val phase: Float, val spin: Float, val color: Color)

/** Gentle falling confetti; a few still pieces when calm motion is on. */
@Composable
fun Confetti(calm: Boolean, modifier: Modifier = Modifier) {
    val pieces = remember {
        val colors = listOf(Sun, Magenta, Sky, Lime, Orange, Grape, Color.White)
        List(46) {
            Piece(Random.nextFloat(), 0.12f + Random.nextFloat() * 0.18f, 7f + Random.nextFloat() * 6f,
                Random.nextFloat(), -4f + Random.nextFloat() * 8f, colors[it % colors.size])
        }
    }
    var time by remember { mutableFloatStateOf(0f) }
    LaunchedEffect(calm) {
        if (calm) return@LaunchedEffect
        val start = withFrameNanos { it }
        while (true) withFrameNanos { time = (it - start) / 1_000_000_000f }
    }
    Canvas(modifier.fillMaxSize()) {
        for (p in pieces) {
            val progress = if (calm) p.phase else (time * p.speed + p.phase) % 1f
            val y = progress * (size.height + 40.dp.toPx()) - 20.dp.toPx()
            val x = p.x * size.width + if (calm) 0f else sin(time * 2 + p.phase * 10) * 14.dp.toPx()
            val s = p.size.dp.toPx()
            val angle = Math.toDegrees((if (calm) p.spin else time * p.spin).toDouble()).toFloat()
            rotate(angle, Offset(x, y)) {
                drawRoundRect(p.color, Offset(x - s / 2, y - s / 3), Size(s, s * 0.6f), CornerRadius(2.dp.toPx()))
            }
        }
    }
}
