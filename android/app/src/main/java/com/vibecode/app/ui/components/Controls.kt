package com.vibecode.app.ui.components

import android.view.HapticFeedbackConstants
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.TextUnit
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.vibecode.app.ui.theme.Lilita
import com.vibecode.app.ui.theme.Night
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun

/** Plays the button sound; provided once by the app root. */
val LocalTapSound = staticCompositionLocalOf<() -> Unit> { {} }

fun gameStyle(size: Float, color: Color = Color.White, align: TextAlign = TextAlign.Center) =
    TextStyle(fontFamily = Lilita, fontSize = size.sp, color = color, textAlign = align, lineHeight = (size * 1.15f).sp)

/** Game lettering that shrinks to fit its line limit. */
@Composable
fun GameText(
    text: String,
    size: Float,
    modifier: Modifier = Modifier,
    color: Color = Color.White,
    maxLines: Int = Int.MAX_VALUE,
    align: TextAlign = TextAlign.Center,
    style: TextStyle = gameStyle(size, color, align),
) {
    BasicText(
        text = text,
        modifier = modifier,
        style = style,
        maxLines = maxLines,
        overflow = TextOverflow.Ellipsis,
        autoSize = if (maxLines == Int.MAX_VALUE) null
        else TextAutoSize.StepBased(minFontSize = (size * 0.55f).sp, maxFontSize = size.sp, stepSize = 0.5.sp),
    )
}

/** Chunky lettering: fill colour with a thick dark outline. */
@Composable
fun OutlinedText(
    text: String,
    size: Float,
    modifier: Modifier = Modifier,
    fill: Color = Color.White,
    stroke: Color = Outline,
    width: Dp = 3.dp,
    maxLines: Int = 2,
) {
    val px = with(LocalDensity.current) { width.toPx() }
    val base = gameStyle(size, stroke)
    Box(modifier.padding(width).clearAndSetSemantics { contentDescription = text }, contentAlignment = Alignment.Center) {
        GameText(text, size, maxLines = maxLines, style = base.copy(drawStyle = Stroke(width = px * 2, join = StrokeJoin.Round)))
        GameText(text, size, maxLines = maxLines, style = base.copy(color = fill))
    }
}

@Composable
fun Modifier.pressable(
    onClick: () -> Unit,
    sound: Boolean = true,
    enabled: Boolean = true,
    role: Role = Role.Button,
): Modifier {
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        if (pressed) 0.93f else 1f, spring(dampingRatio = 0.55f, stiffness = Spring.StiffnessMedium), label = "press",
    )
    val view = LocalView.current
    val tapSound = LocalTapSound.current
    return graphicsLayer {
        scaleX = scale
        scaleY = scale
    }.clickable(interaction, indication = null, enabled = enabled, role = role) {
        view.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
        if (sound) tapSound()
        onClick()
    }
}

/** Stretches a glossy plate to any width while keeping its rounded ends undistorted. */
@Composable
fun Plate(name: String, modifier: Modifier = Modifier) {
    val bitmap = rememberArt(name) ?: return
    Canvas(modifier) {
        val cap = minOf(bitmap.height * 0.5f, bitmap.width * 0.3f).toInt()
        val scale = size.height / bitmap.height
        val capW = minOf((cap * scale).toInt(), size.width.toInt() / 2)
        val h = size.height.toInt()
        val w = size.width.toInt()
        drawImage(bitmap, IntOffset(cap, 0), IntSize(bitmap.width - 2 * cap, bitmap.height),
            IntOffset(capW - 1, 0), IntSize(maxOf(w - 2 * capW + 2, 1), h))
        drawImage(bitmap, IntOffset.Zero, IntSize(cap, bitmap.height), IntOffset.Zero, IntSize(capW, h))
        drawImage(bitmap, IntOffset(bitmap.width - cap, 0), IntSize(cap, bitmap.height), IntOffset(w - capW, 0), IntSize(capW, h))
    }
}

/** Glossy plate button from the artwork with a real text label. */
@Composable
fun WackyButton(
    title: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    plate: String = "yellow",
    icon: String? = null,
    height: Dp = 64.dp,
    textSize: Float = 24f,
    enabled: Boolean = true,
    tag: String = "",
) {
    val dark = plate in listOf("yellow", "cream", "lime", "orange")
    Box(
        modifier
            .height(height)
            .pressable(onClick, enabled = enabled)
            .testTag(tag)
            .semantics { contentDescription = title },
        contentAlignment = Alignment.Center,
    ) {
        Plate(if (enabled) "btn_$plate" else "btn_disabled", Modifier.fillMaxSize())
        Row(
            Modifier.padding(horizontal = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(5.dp, Alignment.CenterHorizontally),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (icon != null) Art("icon_$icon", Modifier.size(height * 0.55f), maxPx = 200)
            if (dark && enabled) GameText(title, textSize, color = Outline, maxLines = 1)
            else OutlinedText(title, textSize, width = 2.dp, maxLines = 1)
        }
    }
}

@Composable
fun BackButton(onClick: () -> Unit, modifier: Modifier = Modifier) {
    Box(
        modifier.size(56.dp).pressable(onClick).testTag("back-button").semantics { contentDescription = "Back" },
        contentAlignment = Alignment.Center,
    ) { Art("icon_back", Modifier.size(54.dp), maxPx = 200) }
}

@Composable
fun TopBar(onBack: () -> Unit, trailing: @Composable () -> Unit = {}) {
    Row(
        Modifier.fillMaxWidth().padding(horizontal = 12.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        BackButton(onBack)
        trailing()
    }
}

/** Full-bleed artwork behind content that keeps clear of the system bars. */
@Composable
fun GameScreen(background: String, modifier: Modifier = Modifier, tint: Color = Night, content: @Composable BoxScope.() -> Unit) {
    Box(Modifier.fillMaxSize()) {
        Canvas(Modifier.fillMaxSize()) { drawRect(tint) }
        Art(background, Modifier.fillMaxSize(), scale = ContentScale.Crop)
        Box(modifier.fillMaxSize().safeDrawingPadding(), contentAlignment = Alignment.TopCenter, content = content)
    }
}

/** Keeps a column phone-sized on tablets. */
fun Modifier.gameColumn(max: Dp = 560.dp) = widthIn(max = max).fillMaxWidth()

/** Wooden heading sign with an outlined title. */
@Composable
fun WoodenSign(title: String, width: Dp = 270.dp, size: Float = 30f) {
    Box(
        Modifier.width(width).height(width * (308f / 544f)).clearAndSetSemantics {
            contentDescription = title
            heading()
        },
        contentAlignment = Alignment.Center,
    ) {
        Art("frame_wooden-sign", Modifier.fillMaxSize(), maxPx = 900)
        OutlinedText(title, size, Modifier.width(width * 0.66f).padding(top = 4.dp), fill = Sun)
    }
}
