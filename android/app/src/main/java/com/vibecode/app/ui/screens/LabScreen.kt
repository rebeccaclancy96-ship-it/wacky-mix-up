package com.vibecode.app.ui.screens

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Close
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Catalogue
import com.vibecode.app.data.GameState
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.OutlinedText
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WackyButton
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Lilac
import com.vibecode.app.ui.theme.Lime
import com.vibecode.app.ui.theme.Magenta
import com.vibecode.app.ui.theme.Night
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet
import kotlin.random.Random

@Composable
fun LabScreen(game: GameViewModel, state: GameState, nav: Nav) {
    var slotA by rememberSaveable { mutableStateOf<String?>(null) }
    var slotB by rememberSaveable { mutableStateOf<String?>(null) }
    var picking by rememberSaveable { mutableStateOf<Int?>(null) }
    var mixing by remember { mutableStateOf(false) }

    val a = slotA
    val b = slotB
    val recipe = if (a != null && b != null) Catalogue.playableRecipe(a, b) else null
    val progress = remember { Animatable(0f) }

    LaunchedEffect(mixing) {
        if (!mixing) return@LaunchedEffect
        val target = recipe ?: return@LaunchedEffect
        progress.snapTo(0f)
        progress.animateTo(1f, tween(if (state.calmMotion) 400 else 1400, easing = LinearEasing))
        val isNew = game.discover(target.id)
        game.select(target.id)
        game.play(if (isNew) "reward" else "reveal")
        slotA = null
        slotB = null
        mixing = false
        nav.push(Routes.reveal(target.id, isNew))
    }

    Box(Modifier.fillMaxSize()) {
        GameScreen("bg_laboratory") {
            Column(
                Modifier.gameColumn().fillMaxSize().padding(horizontal = 12.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                TopBar({ nav.pop() })
                WoodenSign("Wacky Laboratory", 270.dp, 26f)
                Box(Modifier.weight(1f, fill = false).heightIn(max = 230.dp)) { Art("home_machine", Modifier.fillMaxSize()) }

                val panel = RoundedCornerShape(28.dp)
                Column(
                    Modifier.fillMaxWidth()
                        .background(Brush.verticalGradient(listOf(Color(0xFF5A2AA8), Color(0xFF3A1A78))), panel)
                        .border(4.dp, Color(0xFFB77CFF), panel)
                        .padding(14.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(14.dp),
                ) {
                    GameText("Choose 2 ingredients to mix!", 20f)
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        SlotTile(slotA, 1, { picking = 0 }, { slotA = null })
                        OutlinedText("+", 40f, fill = Sun)
                        SlotTile(slotB, 2, { picking = 1 }, { slotB = null })
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        WackyButton("Mix It Up!", {
                            if (recipe != null) {
                                game.play("mix-start")
                                mixing = true
                            }
                        }, Modifier.weight(1.2f), plate = "lime", height = 64.dp, textSize = 25f,
                            enabled = recipe != null && !mixing, tag = "mix-it-up-button")
                        WackyButton("Surprise", {
                            val pick = Catalogue.playable.random()
                            val flip = Random.nextBoolean()
                            slotA = if (flip) pick.a else pick.b
                            slotB = if (flip) pick.b else pick.a
                            game.play("select")
                        }, Modifier.weight(1f), plate = "purple", icon = "surprise", height = 64.dp, textSize = 18f,
                            tag = "surprise-mix-button")
                    }
                }
                Spacer(Modifier.weight(0.3f))
            }
        }

        picking?.let { slot ->
            val other = if (slot == 0) slotB else slotA
            IngredientPicker(
                allowed = if (other != null) Catalogue.mates(other) else Catalogue.firstOptions,
                onClose = { picking = null },
                onPick = {
                    if (slot == 0) slotA = it else slotB = it
                    game.play("select")
                    picking = null
                },
            )
        }

        if (mixing) {
            BackHandler { mixing = false }
            MixingOverlay(slotA, slotB, progress.value, state.calmMotion)
        }
    }
}

@Composable
private fun SlotTile(id: String?, number: Int, onPick: () -> Unit, onRemove: () -> Unit) {
    val ingredient = id?.let { Catalogue.byId[it] }
    Box(Modifier.size(124.dp, 120.dp)) {
        Box(
            Modifier.fillMaxSize().pressable(onPick).testTag("slot-$number").semantics {
                contentDescription = ingredient?.let { "Ingredient $number: ${it.name}. Tap to change." } ?: "Choose ingredient $number"
            },
            contentAlignment = Alignment.Center,
        ) {
            AnimatedContent(ingredient, transitionSpec = { (scaleIn() + fadeIn()) togetherWith fadeOut() }, label = "slot") { ing ->
                if (ing == null) {
                    Art("lab_ingredient-slot", Modifier.fillMaxSize(), maxPx = 400)
                } else {
                    val shape = RoundedCornerShape(22.dp)
                    Column(
                        Modifier.fillMaxSize().padding(4.dp)
                            .background(Brush.verticalGradient(listOf(Grape, Violet)), shape)
                            .border(3.dp, Lilac, shape).padding(6.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                    ) {
                        Art(ing.art, Modifier.weight(1f).fillMaxWidth(), maxPx = 300)
                        GameText(ing.name, 15f, maxLines = 1)
                    }
                }
            }
        }
        if (ingredient != null) {
            Box(
                Modifier.align(Alignment.TopEnd).offset(10.dp, (-10).dp).size(40.dp).pressable(onRemove)
                    .testTag("remove-$number").semantics { contentDescription = "Remove ingredient $number" }
                    .padding(6.dp).background(Magenta, CircleShape).border(2.dp, Color.White, CircleShape),
                contentAlignment = Alignment.Center,
            ) { Icon(Icons.Filled.Close, null, Modifier.size(18.dp), tint = Color.White) }
        }
    }
}

/** Two specimen capsules and a paw-print burst. Gentle, never flashing. */
@Composable
private fun MixingOverlay(a: String?, b: String?, progress: Float, calm: Boolean) {
    val loop = rememberInfiniteTransition(label = "mix")
    val spin by loop.animateFloat(0f, 360f, infiniteRepeatable(tween(3000, easing = LinearEasing)), label = "spin")
    val pulse by loop.animateFloat(-1f, 1f, infiniteRepeatable(tween(500), RepeatMode.Reverse), label = "pulse")
    Column(
        Modifier.fillMaxSize().background(Night).pointerInput(Unit) {}
            .semantics { contentDescription = "Mixing your creature" },
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(18.dp, Alignment.CenterVertically),
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(22.dp)) {
            listOf("lab_blue-chamber" to a, "lab_pink-chamber" to b).forEach { (frame, id) ->
                Box(Modifier.size(130.dp, 210.dp), contentAlignment = Alignment.Center) {
                    Art(frame, Modifier.fillMaxSize())
                    id?.let { Catalogue.byId[it] }?.let {
                        Art(it.art, Modifier.width(86.dp).height(86.dp).offset(y = (-6 + if (calm) 0f else pulse * 4).dp), maxPx = 300)
                    }
                }
            }
        }
        Art("lab_mixing-burst", Modifier.size(210.dp).graphicsLayer {
            if (!calm) {
                rotationZ = spin
                scaleX = 1.01f + pulse * 0.07f
                scaleY = scaleX
            }
            blendMode = BlendMode.Screen
        })
        OutlinedText("Mixing...", 34f)
        LinearProgressIndicator(
            progress = { progress },
            modifier = Modifier.padding(horizontal = 60.dp).fillMaxWidth().height(14.dp),
            color = Lime,
            trackColor = Violet,
        )
    }
}
