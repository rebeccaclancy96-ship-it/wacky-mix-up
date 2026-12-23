package com.vibecode.app.ui.screens

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.requiredWidth
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.QuestionMark
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.GameState
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.OutlinedText
import com.vibecode.app.ui.components.TrophyReveal
import com.vibecode.app.ui.components.WackyButton
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Night
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet
import kotlinx.coroutines.delay

/** Shows the one-time trophy celebration on top of a screen when it's pending. */
@Composable
fun TrophyOverlay(game: GameViewModel, state: GameState, nav: Nav, delayMs: Long) {
    var ready by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        delay(delayMs)
        ready = true
    }
    if (ready && state.pendingTrophyReveal) {
        TrophyReveal(
            calm = state.calmMotion,
            onSound = { game.play("reward") },
            onVisit = {
                game.finishTrophyReveal()
                nav.push(Routes.LEGEND_LAB)
            },
            onClose = { game.finishTrophyReveal() },
        )
    }
}

@Composable
fun HomeScreen(game: GameViewModel, state: GameState, nav: Nav) {
    LaunchedEffect(Unit) {
        if (state.trophyAwarded && state.pendingLegendaryReveal) nav.push(Routes.legendReveal(true))
    }
    val appear = remember { Animatable(0.6f) }
    LaunchedEffect(Unit) { appear.animateTo(1f, spring(dampingRatio = 0.6f, stiffness = 180f)) }
    val bobbing by rememberInfiniteTransition(label = "home").animateFloat(
        -1f, 1f, infiniteRepeatable(tween(1700), RepeatMode.Reverse), label = "bob",
    )
    val bob = if (state.calmMotion) 0f else bobbing

    Box(Modifier.fillMaxSize()) {
        GameScreen("home_background") {
            BoxWithConstraints(Modifier.fillMaxSize(), contentAlignment = Alignment.TopCenter) {
                val w = minOf(maxWidth, 560.dp, maxHeight * 0.52f)
                val h = maxHeight
                Box(Modifier.width(w).fillMaxSize()) {
                    val centerY = h * 0.52f
                    CenteredArt("home_machine", w * 0.5f, centerY - 5.dp, w * 0.74f, 1f, null)
                    CenteredArt("home_explorer", w * 0.2f, centerY + 48.dp + (bob * 3).dp, w * 0.6f, 1f, "The explorer")
                    CenteredArt("home_dinosaur", w * 0.82f, centerY + 66.dp - (bob * 3).dp, w * 0.5f, 1f, "The purple dinosaur")

                    Column(Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Box(
                            Modifier.padding(top = 8.dp)
                                .background(Night, CircleShape).border(3.dp, Grape, CircleShape)
                                .padding(horizontal = 18.dp, vertical = 5.dp),
                        ) { GameText("OFFTHEGRID GAMES™", w.value * 0.043f) }
                        Art(
                            "home_logo",
                            Modifier.width(w * 0.88f).height(w * 0.88f * (361f / 671f)).graphicsLayer {
                                scaleX = appear.value
                                scaleY = appear.value
                            },
                            "Wacky Mix-Up! Kids Edition",
                        )
                        Tagline(w)
                        Spacer(Modifier.weight(1f))
                        WackyButton("LET'S PLAY!", { nav.push(Routes.LAB) }, Modifier.fillMaxWidth().padding(horizontal = 20.dp),
                            icon = "play", height = minOf(88.dp, h * 0.105f), textSize = 40f, tag = "lets-play-button")
                        Row(
                            Modifier.fillMaxWidth().padding(start = 12.dp, end = 12.dp, top = 14.dp, bottom = 10.dp),
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            val tile = Modifier.weight(1f)
                            HomeTile("MY\nCREATURES", "collection", Color(0xFFC25BFF), Color(0xFF7A2BC0), tile, "tile-my-creatures") {
                                nav.push(Routes.COLLECTION)
                            }
                            HomeTile("MIX-UP\nLAB", "lab", Color(0xFF8CEB3C), Color(0xFF3DAA1A), tile, "tile-lab") { nav.push(Routes.LAB) }
                            HomeTile("DRESS\nUP", "dress-up", Color(0xFFFF6FCB), Color(0xFFD01C8E), tile, "tile-dress-up") {
                                nav.push(Routes.DRESS_UP)
                            }
                            HomeTile("PLAY-\nGROUND", "playground", Color(0xFF55B8FF), Color(0xFF1C6FD6), tile, "tile-playground") {
                                nav.push(Routes.PLAYGROUND)
                            }
                        }
                    }
                }
                Row(Modifier.width(minOf(maxWidth, 600.dp)).padding(horizontal = 10.dp, vertical = 4.dp)) {
                    CornerButton("How to Play", "corner-how-to-play", { nav.push(Routes.HOW_TO) }) {
                        Icon(Icons.Filled.QuestionMark, null, tint = Color.White)
                    }
                    Spacer(Modifier.weight(1f))
                    CornerButton("Settings", "corner-settings", { nav.push(Routes.SETTINGS) }) {
                        Icon(Icons.Filled.Settings, null, tint = Color.White)
                    }
                }
            }
        }
        TrophyOverlay(game, state, nav, 800)
    }
}

@Composable
private fun CenteredArt(name: String, cx: Dp, cy: Dp, width: Dp, aspect: Float, description: String?) {
    Art(
        name,
        Modifier.offset(cx - width / 2, cy - width / aspect / 2).requiredWidth(width).height(width / aspect),
        description,
        scale = ContentScale.Fit,
    )
}

@Composable
private fun Tagline(w: Dp) {
    Box(
        Modifier.offset(y = -(w * 0.04f)).width(w * 0.66f).height(w * 0.66f * (308f / 544f))
            .semantics(mergeDescendants = true) { contentDescription = "Mix it! Make it! Get Wacky!" },
        contentAlignment = Alignment.Center,
    ) {
        Art("frame_wooden-sign", Modifier.fillMaxSize())
        Column(Modifier.padding(top = 4.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            OutlinedText("Mix it! Make it!", w.value * 0.048f, width = 2.dp, maxLines = 1)
            OutlinedText("Get Wacky!", w.value * 0.056f, fill = Sun, width = 2.dp, maxLines = 1)
        }
    }
}

@Composable
private fun CornerButton(label: String, tag: String, onClick: () -> Unit, icon: @Composable () -> Unit) {
    Box(
        Modifier.size(52.dp).pressable(onClick).testTag(tag).semantics { contentDescription = label }
            .padding(3.dp).background(Violet, CircleShape).border(3.dp, Sun, CircleShape),
        contentAlignment = Alignment.Center,
    ) { icon() }
}

@Composable
private fun HomeTile(title: String, icon: String, top: Color, bottom: Color, modifier: Modifier, tag: String, onClick: () -> Unit) {
    val shape = RoundedCornerShape(22.dp)
    Column(
        modifier.pressable(onClick).testTag(tag)
            .shadow(5.dp, shape)
            .background(Brush.verticalGradient(listOf(top, bottom)), shape)
            .border(4.dp, Outline, shape)
            .padding(4.dp)
            .border(2.dp, Color.White.copy(alpha = 0.45f), RoundedCornerShape(18.dp))
            .padding(vertical = 6.dp, horizontal = 2.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Art("icon_$icon", Modifier.size(48.dp), maxPx = 200)
        OutlinedText(title, 14f, Modifier.fillMaxWidth(), width = 2.dp, maxLines = 2)
    }
}
