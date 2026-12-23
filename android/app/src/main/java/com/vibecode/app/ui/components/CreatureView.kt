package com.vibecode.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.requiredSize
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithContent
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Recipe
import com.vibecode.app.data.Slot
import com.vibecode.app.data.WardrobeFit

/** One painted creature, dressed using its per-creature landmarks so everything moves together. */
@Composable
fun CreatureView(
    recipe: Recipe,
    size: Dp,
    modifier: Modifier = Modifier,
    outfit: Map<Slot, String> = emptyMap(),
    sparkles: Boolean = false,
) {
    val ids = outfit.values.sorted()
    val stage = remember(recipe.id, ids, size) { WardrobeFit.stage(recipe.id, ids, size.value, size.value) }
    val maxPx = with(LocalDensity.current) { size.roundToPx() }
    Box(modifier.size(size).clearAndSetSemantics { contentDescription = recipe.name }) {
        if (stage != null) {
            Canvas(Modifier.size(size)) {
                val w = (stage.width * 0.5f).dp.toPx()
                val h = (stage.height * 0.07f).dp.toPx()
                drawOval(
                    Color.Black.copy(alpha = 0.2f),
                    Offset((stage.x + stage.width / 2).dp.toPx() - w / 2, (stage.y + stage.height * 0.97f).dp.toPx() - h / 2),
                    Size(w, h),
                )
            }
            stage.back.forEach { Wearable(it, maxPx) }
            Art(
                recipe.art,
                Modifier.align(Alignment.TopStart).offset(stage.x.dp, stage.y.dp).requiredSize(stage.width.dp, stage.height.dp),
                scale = ContentScale.FillBounds,
                maxPx = maxPx,
            )
            stage.front.forEach { Wearable(it, maxPx) }
        }
        if (sparkles) {
            Sparkle(size, 0.13f, 0.2f, 0.08f)
            Sparkle(size, 0.85f, 0.24f, 0.1f)
            Sparkle(size, 0.82f, 0.75f, 0.06f)
        }
    }
}

@Composable
private fun Wearable(p: WardrobeFit.Placed, maxPx: Int) {
    Art(
        "acc_${p.id}",
        Modifier
            .offset((p.centerX - p.width / 2).dp, (p.centerY - p.height / 2).dp)
            .requiredSize(p.width.dp, p.height.dp)
            .graphicsLayer { rotationZ = p.angle }
            .drawWithContent {
                when (p.clip) {
                    WardrobeFit.Clip.None -> drawContent()
                    WardrobeFit.Clip.Top -> clipRect(bottom = size.height * p.splitY) { this@drawWithContent.drawContent() }
                    WardrobeFit.Clip.Bottom -> clipRect(top = size.height * p.splitY) { this@drawWithContent.drawContent() }
                }
            },
        scale = ContentScale.FillBounds,
        maxPx = maxPx,
    )
}

@Composable
private fun Sparkle(box: Dp, x: Float, y: Float, s: Float) {
    Icon(
        Icons.Filled.AutoAwesome, null,
        Modifier.offset(box * x - box * s / 2, box * y - box * s / 2).size(box * s),
        tint = Color(0xFFFFE746),
    )
}
