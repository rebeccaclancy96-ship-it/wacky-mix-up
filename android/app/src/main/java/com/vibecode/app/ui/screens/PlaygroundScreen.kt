package com.vibecode.app.ui.screens

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowCircleUp
import androidx.compose.material.icons.filled.Bedtime
import androidx.compose.material.icons.filled.BubbleChart
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.Restaurant
import androidx.compose.material.icons.filled.TouchApp
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.TransformOrigin
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Ability
import com.vibecode.app.data.Catalogue
import com.vibecode.app.data.GameState
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.data.Legendary
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.CreatureView
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.NoCreaturesYet
import com.vibecode.app.ui.components.OutlinedText
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Cream
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Lime
import com.vibecode.app.ui.theme.Magenta
import com.vibecode.app.ui.theme.Orange
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sky
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.abs
import kotlin.random.Random

private enum class Play { None, Dance, Tickle, Bounce, Nap, Feed }

private class Bubble(val id: Int, val x: Float, val size: Float, val color: Color, val delayMs: Int)

private val bubbleColors = listOf(Sky, Magenta, Sun, Lime, Grape, Orange)
private val foods = listOf("banana", "pizza", "donut", "strawberry")
private val foodLines = mapOf(
    "banana" to "Ooh, a banana! Peel-ing great!", "pizza" to "Pizza! Extra cheesy!",
    "donut" to "A donut! Sprinkle party!", "strawberry" to "Yum, a juicy strawberry!",
)

/** Eases through keyframes given as (seconds, value) pairs, starting at rest. */
private fun frames(t: Float, vararg points: Pair<Float, Float>, rest: Float = 0f): Float {
    var lastT = 0f
    var lastV = rest
    for ((time, value) in points) {
        if (t <= time) {
            val f = if (time <= lastT) 1f else FastOutSlowInEasing.transform((t - lastT) / (time - lastT))
            return lastV + (value - lastV) * f
        }
        lastT = time
        lastV = value
    }
    return lastV
}

@Composable
fun PlaygroundScreen(game: GameViewModel, state: GameState, nav: Nav) {
    val recipe = state.active
    if (recipe == null) {
        NoCreaturesYet("Playground", { nav.pop() }, { nav.replace(Routes.LAB) })
        return
    }
    val scope = rememberCoroutineScope()
    var action by remember { mutableStateOf(Play.None) }
    var napping by remember { mutableStateOf(false) }
    var message by remember { mutableStateOf("") }
    var talking by remember { mutableStateOf(false) }
    var food by remember { mutableStateOf<String?>(null) }
    var menuOpen by remember { mutableStateOf(false) }
    var pops by remember { mutableIntStateOf(0) }
    var abilityTick by remember { mutableIntStateOf(0) }
    var heartTick by remember { mutableIntStateOf(0) }
    var nextBubble by remember { mutableIntStateOf(0) }
    val bubbles = remember { mutableStateListOf<Bubble>() }
    val clock = remember { Animatable(2f) }
    val jobs = remember { mutableMapOf<String, Job>() }

    fun say(text: String) {
        message = text
        talking = true
        jobs["say"]?.cancel()
        jobs["say"] = scope.launch {
            delay(1800)
            talking = false
        }
    }

    fun run(next: Play) {
        abilityTick++
        napping = false
        action = next
        game.play(
            when (next) {
                Play.Dance -> "dance"
                Play.Tickle -> "giggle"
                Play.Bounce -> "bounce"
                Play.Feed -> "feed"
                else -> "tap"
            },
        )
        jobs["move"]?.cancel()
        jobs["move"] = scope.launch {
            clock.snapTo(0f)
            clock.animateTo(1.8f, tween(1800, easing = LinearEasing))
        }
        when (next) {
            Play.Dance -> say(listOf("Wiggle wiggle!", "Look at me go!", "Boogie time!").random())
            Play.Tickle -> {
                say(listOf("Hee hee hee!", "That tickles!", "Giggle giggle!").random())
                heartTick++
            }
            Play.Bounce -> say(listOf("Boing!", "Wheee!", "Up, up, up!").random())
            else -> Unit
        }
    }

    fun toggleNap() {
        napping = !napping
        game.play("nap")
        say(if (napping) "Zzz... so sleepy..." else "Good morning!")
    }

    fun feed(item: String) {
        napping = false
        food = item
        jobs["feed"]?.cancel()
        jobs["feed"] = scope.launch {
            delay(450)
            run(Play.Feed)
            say(foodLines.getValue(item))
            delay(250)
            food = null
        }
    }

    val breathe by rememberInfiniteTransition(label = "nap").animateFloat(
        0.97f, 1.03f, infiniteRepeatable(tween(1600), RepeatMode.Reverse), label = "breath",
    )

    GameScreen("bg_ingredients", tint = Color(0xFF1D6B3A)) {
        Column(
            Modifier.gameColumn(600.dp).fillMaxSize(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            TopBar({ nav.pop() }) {
                Row(
                    Modifier.height(44.dp).background(Violet, CircleShape).padding(horizontal = 14.dp)
                        .testTag("pop-count").semantics(mergeDescendants = true) { contentDescription = "Bubbles popped: $pops" },
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp),
                ) {
                    Icon(Icons.Filled.BubbleChart, null, tint = Color.White)
                    GameText("$pops", 18f)
                }
            }
            WoodenSign("Playground", 190.dp, 22f)
            CreatureStrip(state) {
                napping = false
                action = Play.None
                game.select(it)
            }

            val shape = RoundedCornerShape(28.dp)
            BoxWithConstraints(
                Modifier.weight(1f).fillMaxWidth().padding(horizontal = 14.dp).border(4.dp, Sun, shape).clip(shape),
                contentAlignment = Alignment.Center,
            ) {
                val stageW = maxWidth
                val stageH = maxHeight
                val side = minOf(stageW - 20.dp, stageH * 0.72f, 440.dp)
                val calm = state.calmMotion
                Art("bg_playground", Modifier.fillMaxSize(), scale = ContentScale.Crop)
                val ability = Legendary.find(recipe.id)?.ability
                if (ability == Ability.CloudFloat) Art("ing_cloud", Modifier.offset(y = side * 0.45f).size(side * 0.8f))

                CreatureView(
                    recipe, side,
                    Modifier.offset(y = 24.dp).testTag("creature")
                        .clickable(remember { MutableInteractionSource() }, indication = null) { run(Play.Tickle) }
                        .graphicsLayer {
                            val t = clock.value
                            transformOrigin = TransformOrigin(0.5f, 1f)
                            var sx = 1f
                            var sy = 1f
                            when {
                                napping -> {
                                    sx = if (calm) 1f else breathe
                                    sy = sx
                                }
                                action == Play.Dance -> {
                                    val r = if (calm) 5f else 12f
                                    rotationZ = frames(t, 0.2f to -r, 0.6f to r, 1.0f to -r, 1.4f to r, 1.6f to 0f)
                                    val jump = (if (calm) 6 else 20).dp.toPx()
                                    translationY = -abs(frames(t, 0.3f to 1f, 0.6f to 0f, 0.9f to 0.6f, 1.2f to 0f, 1.5f to 0.3f, 1.8f to 0f)) * jump
                                }
                                action == Play.Bounce -> {
                                    val jump = (if (calm) 25 else 90).dp.toPx()
                                    translationY = -frames(t, 0f to 0f, 0.3f to 1f, 0.6f to 0f, 0.9f to 0.6f, 1.2f to 0f, 1.5f to 0.3f, 1.8f to 0f) * jump
                                    sx = frames(t, 0f to 1f, 0.15f to 0.96f, 0.35f to 1f, 0.5f to 0.98f, 0.8f to 1f, rest = 1f)
                                    sy = frames(t, 0f to 1f, 0.15f to 1.08f, 0.35f to 1f, 0.5f to 1.04f, 0.8f to 1f, rest = 1f)
                                }
                                action == Play.Tickle -> {
                                    sx = frames(t, 0f to 1f, 0.15f to 1.12f, 0.35f to 1f, 0.5f to 1.06f, 0.8f to 1f, rest = 1f)
                                    sy = frames(t, 0f to 1f, 0.15f to 0.9f, 0.35f to 1f, 0.5f to 0.95f, 0.8f to 1f, rest = 1f)
                                }
                                action == Play.Feed -> {
                                    sx = frames(t, 0f to 1f, 0.15f to 0.94f, 0.35f to 1f, 0.5f to 0.97f, 0.8f to 1f, rest = 1f)
                                    sy = frames(t, 0f to 1f, 0.15f to 1.1f, 0.35f to 1f, 0.5f to 1.05f, 0.8f to 1f, rest = 1f)
                                }
                            }
                            scaleX = sx
                            scaleY = sy
                        },
                    state.outfit(recipe.id),
                )

                if (abilityTick > 0 && ability == Ability.RainbowBubbles) key(abilityTick) { BubbleStream(calm) }
                if (abilityTick > 0 && ability == Ability.ShootingStars) key(abilityTick) { StarShower(calm) }
                if (heartTick > 0) key(heartTick) { HeartBurst() }

                food?.let { Art("ing_$it", Modifier.offset(70.dp, 70.dp).size(70.dp), maxPx = 250) }
                if (napping) OutlinedText("Zzz", 30f, Modifier.offset(80.dp, -side * 0.45f), fill = Sky)

                bubbles.forEach { b ->
                    key(b.id) {
                        FloatingBubble(b, stageW, stageH) {
                            if (bubbles.remove(b)) {
                                pops++
                                game.popBubble()
                                game.play("bubble-pop")
                            }
                        }
                    }
                }
                androidx.compose.animation.AnimatedVisibility(
                    talking, Modifier.align(Alignment.TopCenter).padding(top = 14.dp, start = 16.dp, end = 16.dp),
                    enter = scaleIn() + fadeIn(), exit = scaleOut() + fadeOut(),
                ) {
                    Box(Modifier.background(Cream, CircleShape).border(3.dp, Sun, CircleShape).padding(horizontal = 16.dp, vertical = 8.dp)) {
                        GameText(message, 19f, Modifier.testTag("speech"), color = Outline)
                    }
                }
            }

            Column(Modifier.padding(start = 14.dp, end = 14.dp, bottom = 8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    ActionPill("Dance", Icons.Filled.MusicNote, Magenta, Modifier.weight(1f)) { run(Play.Dance) }
                    ActionPill("Tickle", Icons.Filled.TouchApp, Color(0xFF1E9BE8), Modifier.weight(1f)) { run(Play.Tickle) }
                    ActionPill("Bounce", Icons.Filled.ArrowCircleUp, Color(0xFF4FAE14), Modifier.weight(1f)) { run(Play.Bounce) }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    ActionPill(if (napping) "Wake" else "Nap", Icons.Filled.Bedtime, Grape, Modifier.weight(1f), "play-nap") { toggleNap() }
                    Box(Modifier.weight(1f)) {
                        ActionPill("Feed", Icons.Filled.Restaurant, Color(0xFFE8740C), Modifier.fillMaxWidth()) { menuOpen = true }
                        DropdownMenu(menuOpen, { menuOpen = false }) {
                            foods.forEach { f ->
                                DropdownMenuItem(
                                    text = { GameText(Catalogue.byId[f]?.name ?: f, 18f, color = Outline) },
                                    leadingIcon = { Art("ing_$f", Modifier.size(34.dp), maxPx = 120) },
                                    onClick = {
                                        menuOpen = false
                                        feed(f)
                                    },
                                    modifier = Modifier.testTag("food-$f"),
                                )
                            }
                        }
                    }
                    ActionPill("Pop Bubbles", Icons.Filled.BubbleChart, Sun, Modifier.weight(1f), dark = true) {
                        game.play("bubble-pop")
                        repeat(6) { i ->
                            bubbles.add(Bubble(nextBubble++, 0.08f + Random.nextFloat() * 0.84f, 54f + Random.nextFloat() * 24f,
                                bubbleColors[i], i * 120))
                        }
                        while (bubbles.size > 18) bubbles.removeAt(0)
                    }
                }
            }
        }
    }
}

@Composable
private fun ActionPill(
    title: String,
    icon: ImageVector,
    color: Color,
    modifier: Modifier,
    tag: String = "play-" + title.lowercase().replace(" ", "-"),
    dark: Boolean = false,
    onClick: () -> Unit,
) {
    val shape = RoundedCornerShape(18.dp)
    Column(
        modifier.pressable(onClick, sound = false).testTag(tag)
            .background(Brush.verticalGradient(listOf(lerp(color, Color.White, 0.18f), color)), shape)
            .border(3.dp, Outline, shape).padding(vertical = 7.dp, horizontal = 4.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        val ink = if (dark) Outline else Color.White
        Icon(icon, null, Modifier.size(24.dp), tint = ink)
        GameText(title, 14f, color = ink, maxLines = 1)
    }
}

@Composable
private fun FloatingBubble(b: Bubble, width: Dp, height: Dp, onPop: () -> Unit) {
    val rise = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        delay(b.delayMs.toLong())
        rise.animateTo(1f, tween(5500, easing = LinearOutSlowInEasing))
    }
    Box(
        Modifier.fillMaxSize().graphicsLayer {
            val start = height.toPx() / 2 + 50.dp.toPx()
            val end = -height.toPx() * 0.38f
            translationX = (b.x - 0.5f) * width.toPx()
            translationY = start + (end - start) * rise.value
        },
        contentAlignment = Alignment.Center,
    ) {
        Box(
            Modifier.size(b.size.dp.coerceAtLeast(64.dp))
                .clickable(remember { MutableInteractionSource() }, indication = null, onClick = onPop)
                .semantics { contentDescription = "Bubble. Tap to pop." }
                .testTag("bubble"),
            contentAlignment = Alignment.Center,
        ) { Orb(b.size.dp, b.color) }
    }
}

@Composable
private fun Orb(size: Dp, color: Color, modifier: Modifier = Modifier) {
    Box(
        modifier.size(size)
            .background(Brush.radialGradient(listOf(Color.White.copy(alpha = 0.9f), color.copy(alpha = 0.6f))), CircleShape)
            .border(2.5.dp, Color.White.copy(alpha = 0.9f), CircleShape),
    )
}

@Composable
private fun oneShot(durationMs: Int): Float {
    val v = remember { Animatable(0f) }
    LaunchedEffect(Unit) { v.animateTo(1f, tween(durationMs, easing = LinearOutSlowInEasing)) }
    return v.value
}

@Composable
private fun HeartBurst() {
    val p = oneShot(1000)
    if (p >= 1f) return
    repeat(5) { i ->
        Icon(Icons.Filled.Favorite, null, Modifier.offset(((i - 2) * 38).dp, (-40 - 110 * p).dp).size(30.dp),
            tint = Magenta.copy(alpha = 1f - p))
    }
}

@Composable
private fun BubbleStream(calm: Boolean) {
    val p = oneShot(if (calm) 600 else 1800)
    if (p >= 1f) return
    repeat(8) { i ->
        Orb((26 + (i % 3) * 8).dp, bubbleColors[i % bubbleColors.size],
            Modifier.offset(((i - 4) * 30 + 15).dp, (40 - 210 * p).dp).graphicsLayer { alpha = 1f - p })
    }
}

@Composable
private fun StarShower(calm: Boolean) {
    val p = oneShot(if (calm) 600 else 1500)
    if (p >= 1f) return
    repeat(6) { i ->
        val fromX = i * 50 - 160f
        val toX = i * 20 - 20f
        val fromY = -190f + (i % 2) * 30
        Art("ing_star", Modifier.offset((fromX + (toX - fromX) * p).dp, (fromY + (120 - fromY) * p).dp)
            .size((24 + (i % 3) * 8).dp).graphicsLayer { alpha = 1f - p }, maxPx = 100)
    }
}
