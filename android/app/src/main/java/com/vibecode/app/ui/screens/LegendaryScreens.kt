package com.vibecode.app.ui.screens

import androidx.activity.compose.BackHandler
import androidx.compose.animation.core.Animatable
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
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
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
import com.vibecode.app.data.Legendary
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.Confetti
import com.vibecode.app.ui.components.CreatureView
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.LegendaryBadge
import com.vibecode.app.ui.components.OutlinedText
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WackyButton
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Cream
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Lilac
import com.vibecode.app.ui.theme.Night
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet
import kotlinx.coroutines.delay

/** The secret ritual room. Only trophy owners can enter. */
@Composable
fun LegendaryLabScreen(game: GameViewModel, state: GameState, nav: Nav) {
    var s0 by rememberSaveable { mutableStateOf<String?>(null) }
    var s1 by rememberSaveable { mutableStateOf<String?>(null) }
    var s2 by rememberSaveable { mutableStateOf<String?>(null) }
    val slots = listOf(s0, s1, s2)
    var picking by rememberSaveable { mutableStateOf<Int?>(null) }
    var phase by remember { mutableIntStateOf(-1) }
    var ritual by remember { mutableStateOf<Pair<String, Boolean>?>(null) }
    var error by remember { mutableStateOf(false) }

    LaunchedEffect(Unit) {
        if (state.trophyAwarded && state.pendingLegendaryReveal) nav.replace(Routes.legendReveal(true))
    }
    LaunchedEffect(ritual) {
        val (dragon, first) = ritual ?: return@LaunchedEffect
        for (p in 0 until 4) {
            phase = p
            delay(if (state.calmMotion) 350 else 950)
        }
        phase = -1
        s0 = null
        s1 = null
        s2 = null
        game.select(dragon)
        ritual = null
        nav.push(Routes.legendReveal(first))
    }

    val ready = slots.filterNotNull().toSet() == Legendary.ritualIngredients && ritual == null

    Box(Modifier.fillMaxSize()) {
        GameScreen("bg_laboratory") {
            Column(
                Modifier.gameColumn().fillMaxSize().padding(horizontal = 14.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                TopBar({ nav.pop() })
                if (!state.trophyAwarded) {
                    Spacer(Modifier.weight(1f))
                    Icon(Icons.Filled.Lock, null, Modifier.size(64.dp), tint = Sun)
                    OutlinedText("This door is locked!", 30f, Modifier.testTag("legendary-locked"))
                    GameText("Discover all 70 creatures to open it.", 17f)
                    Spacer(Modifier.weight(1f))
                } else {
                    WoodenSign("Legendary Laboratory", 290.dp, 22f)
                    Box(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                        Box(Modifier.fillMaxSize().background(Brush.radialGradient(listOf(Sun.copy(alpha = 0.5f), Color.Transparent))))
                        Art("legend_dragon_base", Modifier.fillMaxSize(), "The base dragon waiting for magic")
                    }
                    GameText("Add Rainbow, Star and Cloud!", 20f)
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        slots.forEachIndexed { i, id -> MagicSlot(id, i + 1) { picking = i } }
                    }
                    if (error) GameText("Oops! The magic fizzled. Please try again.", 15f, color = Sun)
                    WackyButton("Mix the Magic!", {
                        val dragon = game.completeRitual()
                        error = dragon == null
                        if (dragon != null) {
                            game.play("mix-start")
                            ritual = dragon.id to game.state.value.pendingLegendaryReveal
                        }
                    }, Modifier.fillMaxWidth().padding(bottom = 14.dp), plate = "lime", icon = "surprise", height = 70.dp,
                        textSize = 28f, enabled = ready, tag = "legendary-mix-button")
                }
            }
        }
        picking?.let { slot ->
            val others = slots.filterIndexed { i, _ -> i != slot }.filterNotNull().toSet()
            IngredientPicker(Legendary.ritualIngredients - others, { picking = null }) {
                when (slot) {
                    0 -> s0 = it
                    1 -> s1 = it
                    else -> s2 = it
                }
                game.play("select")
                picking = null
            }
        }
        if (phase >= 0) {
            BackHandler {}
            MagicOverlay(phase, state.calmMotion)
        }
    }
}

@Composable
private fun MagicSlot(id: String?, number: Int, onClick: () -> Unit) {
    val ing = id?.let { Catalogue.byId[it] }
    Box(
        Modifier.size(104.dp).pressable(onClick).testTag("legend-slot-$number").semantics {
            contentDescription = ing?.let { "Magic slot $number: ${it.name}. Tap to change." } ?: "Choose magic ingredient $number"
        },
    ) {
        if (ing == null) {
            Art("lab_ingredient-slot", Modifier.fillMaxSize(), maxPx = 300)
        } else {
            val shape = RoundedCornerShape(22.dp)
            Column(
                Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Grape, Violet)), shape)
                    .border(3.dp, Lilac, shape).padding(8.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Art(ing.art, Modifier.weight(1f).fillMaxWidth(), maxPx = 250)
                GameText(ing.name, 14f, maxLines = 1)
            }
        }
    }
}

/** Glowing potion, rainbow swirl, star shower, soft cloud puff. */
@Composable
private fun MagicOverlay(phase: Int, calm: Boolean) {
    val spin = remember { Animatable(0f) }
    LaunchedEffect(phase) {
        spin.snapTo(0f)
        if (!calm) spin.animateTo(1f, tween(900))
    }
    val titles = listOf("Glowing potion...", "Rainbow swirl...", "Star shower...", "Soft cloud puff...")
    Column(
        Modifier.fillMaxSize().background(Night).pointerInput(Unit) {}.semantics { contentDescription = "Making magic" },
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(24.dp, Alignment.CenterVertically),
    ) {
        Box(Modifier.fillMaxWidth().size(280.dp), contentAlignment = Alignment.Center) {
            when (phase) {
                0 -> Art("lab_mixing-burst", Modifier.size(260.dp).graphicsLayer {
                    scaleX = 0.92f + spin.value * 0.16f
                    scaleY = scaleX
                    blendMode = BlendMode.Screen
                })
                1 -> Art("ing_rainbow", Modifier.size(220.dp).graphicsLayer { rotationZ = spin.value * 360 })
                2 -> repeat(9) { i ->
                    Art("ing_star", Modifier.offset(((i - 4) * 32).dp, (-130 + 240 * spin.value).dp).size((46 + (i % 3) * 10).dp)
                        .graphicsLayer { alpha = 1f - spin.value * 0.8f }, maxPx = 150)
                }
                else -> Art("ing_cloud", Modifier.size(230.dp).graphicsLayer {
                    scaleX = 0.8f + spin.value * 0.45f
                    scaleY = scaleX
                    alpha = 1f - spin.value * 0.3f
                })
            }
        }
        OutlinedText(titles[phase.coerceIn(0, 3)], 32f)
    }
}

/** "Wow! You discovered ..." for the one chosen dragon. */
@Composable
fun LegendaryRevealScreen(game: GameViewModel, state: GameState, nav: Nav, first: Boolean) {
    val legend = state.legendary
    val shown = remember { Animatable(0.2f) }
    LaunchedEffect(Unit) {
        if (legend != null) {
            game.finishLegendaryReveal()
            if (first) game.play("reward")
        }
        shown.animateTo(1f, spring(dampingRatio = 0.55f, stiffness = 110f))
    }
    Box(Modifier.fillMaxSize()) {
        GameScreen("bg_collection") {
            Column(
                Modifier.gameColumn().fillMaxSize().padding(horizontal = 14.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                if (legend == null) {
                    TopBar({ nav.pop() })
                } else {
                    OutlinedText(if (first) "Wow! You discovered ${legend.name}!" else "Say hi to ${legend.name} again!", 28f,
                        Modifier.padding(top = 8.dp), fill = Sun)
                    LegendaryBadge()
                    BoxWithConstraints(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                        CreatureView(legend.recipe, minOf(maxWidth, maxHeight), Modifier.graphicsLayer {
                            scaleX = shown.value
                            scaleY = shown.value
                        }, state.outfit(legend.id), sparkles = true)
                    }
                    val card = RoundedCornerShape(24.dp)
                    Column(
                        Modifier.fillMaxWidth().background(Cream, card).border(4.dp, Sun, card).padding(14.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(6.dp),
                    ) {
                        Box(Modifier.background(Grape, CircleShape).border(3.dp, Outline, CircleShape).padding(horizontal = 20.dp, vertical = 4.dp)) {
                            GameText(legend.name, 30f, maxLines = 1)
                        }
                        GameText(legend.personality, 17f, color = Violet)
                        GameText("Loves ${legend.snack.lowercase()}. ${legend.abilityName}.", 15f, color = Outline)
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        WackyButton("Play with Me", {
                            game.select(legend.id)
                            nav.replace(Routes.PLAYGROUND)
                        }, Modifier.weight(1f), plate = "blue", icon = "playground", height = 60.dp, textSize = 19f, tag = "legend-play")
                        WackyButton("Dress Me Up", {
                            game.select(legend.id)
                            nav.replace(Routes.DRESS_UP)
                        }, Modifier.weight(1f), plate = "pink", icon = "dress-up", height = 60.dp, textSize = 19f, tag = "legend-dress")
                    }
                    WackyButton("Home", { nav.home() }, Modifier.fillMaxWidth().padding(bottom = 8.dp), plate = "purple",
                        height = 52.dp, textSize = 19f, tag = "home-button")
                }
            }
        }
        if (legend != null) Confetti(state.calmMotion)
    }
}
