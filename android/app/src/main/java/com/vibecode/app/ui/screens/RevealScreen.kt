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
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Catalogue
import com.vibecode.app.data.GameState
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.Confetti
import com.vibecode.app.ui.components.CreatureView
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.OutlinedText
import com.vibecode.app.ui.components.WackyButton
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.theme.Cream
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Magenta
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet

@Composable
fun RevealScreen(game: GameViewModel, state: GameState, nav: Nav, id: String, isNew: Boolean) {
    val recipe = Catalogue.recipes[id]
    val shown = remember { Animatable(0.2f) }
    LaunchedEffect(Unit) { shown.animateTo(1f, spring(dampingRatio = 0.55f, stiffness = 130f)) }
    val glow by rememberInfiniteTransition(label = "glow").animateFloat(
        0.94f, 1.06f, infiniteRepeatable(tween(1800), RepeatMode.Reverse), label = "rays",
    )

    Box(Modifier.fillMaxSize()) {
        GameScreen("bg_collection") {
            if (recipe != null && state.isUnlocked(id)) {
                Column(
                    Modifier.gameColumn(680.dp).fillMaxSize().padding(horizontal = 14.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    OutlinedText(if (isNew) "New Creature Discovered!" else "Look who's back!", 28f,
                        Modifier.padding(top = 8.dp), fill = Sun)
                    BoxWithConstraints(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                        val side = minOf(maxWidth, maxHeight, 520.dp)
                        Box(Modifier.size(side).graphicsLayer {
                            scaleX = if (state.calmMotion) 1f else glow
                            scaleY = scaleX
                        }.background(Brush.radialGradient(listOf(Color.White.copy(alpha = 0.85f), Magenta.copy(alpha = 0f)))))
                        CreatureView(recipe, side, Modifier.graphicsLayer {
                            scaleX = shown.value
                            scaleY = shown.value
                            rotationZ = (1f - shown.value) * -22f
                        }, state.outfit(id), sparkles = true)
                    }

                    val card = RoundedCornerShape(26.dp)
                    Column(
                        Modifier.fillMaxWidth().background(Cream, card).border(4.dp, Sun, card).padding(14.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(6.dp),
                    ) {
                        Box(Modifier.background(Grape, CircleShape).border(3.dp, Outline, CircleShape).padding(horizontal = 20.dp, vertical = 4.dp)) {
                            GameText(recipe.name, 32f, Modifier.semantics { heading() }, maxLines = 1)
                        }
                        Catalogue.parts(recipe)?.let { (x, y) ->
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                Art(x.art, Modifier.size(40.dp), maxPx = 120)
                                GameText("${x.name} + ${y.name}", 17f, Modifier.weight(1f, fill = false), color = Outline, maxLines = 2)
                                Art(y.art, Modifier.size(40.dp), maxPx = 120)
                            }
                        }
                        GameText(recipe.funFact, 17f, color = Violet)
                    }

                    Column(Modifier.padding(bottom = 8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            WackyButton("Mix Again", { nav.pop() }, Modifier.weight(1f), plate = "lime", icon = "again",
                                height = 60.dp, textSize = 19f, tag = "mix-another-button")
                            WackyButton("Play with Me", {
                                game.select(id)
                                nav.replace(Routes.PLAYGROUND)
                            }, Modifier.weight(1f), plate = "blue", icon = "playground", height = 60.dp, textSize = 19f, tag = "play-with-me")
                        }
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            WackyButton("Dress Me Up", {
                                game.select(id)
                                nav.replace(Routes.DRESS_UP)
                            }, Modifier.weight(1f), plate = "pink", icon = "dress-up", height = 56.dp, textSize = 19f, tag = "dress-me-up")
                            WackyButton("Home", { nav.home() }, Modifier.weight(1f), plate = "purple", height = 56.dp, textSize = 19f, tag = "home-button")
                        }
                    }
                }
            }
        }
        if (isNew) Confetti(state.calmMotion)
        TrophyOverlay(game, state, nav, 2800)
    }
}
