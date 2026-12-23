package com.vibecode.app.ui.screens

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Accessory
import com.vibecode.app.data.GameState
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.data.WardrobeFit
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.CreatureView
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.NoCreaturesYet
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Cream
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Lime
import com.vibecode.app.ui.theme.Magenta
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun
import kotlinx.coroutines.delay

@Composable
fun DressUpScreen(game: GameViewModel, state: GameState, nav: Nav) {
    val recipe = state.active
    if (recipe == null) {
        NoCreaturesYet("Dress Up", { nav.pop() }, { nav.replace(Routes.LAB) })
        return
    }
    var note by remember { mutableStateOf<String?>(null) }
    var noteText by remember { mutableStateOf("") }
    var wiggle by remember { mutableIntStateOf(0) }
    val scale by animateFloatAsState(if (wiggle % 2 == 0) 1f else 1.05f, spring(dampingRatio = 0.45f), label = "wiggle")
    LaunchedEffect(note) {
        if (note != null) {
            delay(2600)
            note = null
        }
    }
    val outfit = state.outfit(recipe.id)

    GameScreen("bg_ingredients", tint = Color(0xFF4A1D6B)) {
        Column(
            Modifier.gameColumn(600.dp).fillMaxSize(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            TopBar({ nav.pop() }) {
                Box(
                    Modifier.pressable({ game.clearOutfit(recipe.id) }).testTag("clear-outfit").height(44.dp)
                        .background(Magenta, CircleShape).border(3.dp, Outline, CircleShape).padding(horizontal = 16.dp),
                    contentAlignment = Alignment.Center,
                ) { GameText("Clear Outfit", 16f) }
            }
            WoodenSign("Dress Up", 170.dp, 22f)
            CreatureStrip(state) { game.select(it) }

            val shape = RoundedCornerShape(28.dp)
            Box(
                Modifier.weight(1f).fillMaxWidth().padding(horizontal = 14.dp).border(4.dp, Sun, shape).clip(shape),
                contentAlignment = Alignment.Center,
            ) {
                Art("bg_dress-up", Modifier.fillMaxSize(), scale = ContentScale.Crop)
                BoxWithConstraints(Modifier.fillMaxSize().padding(8.dp), contentAlignment = Alignment.Center) {
                    CreatureView(recipe, minOf(maxWidth, maxHeight, 460.dp), Modifier.offset(y = 6.dp).graphicsLayer {
                        scaleX = scale
                        scaleY = scale
                    }, outfit)
                }
                androidx.compose.animation.AnimatedVisibility(
                    note != null,
                    Modifier.align(Alignment.TopCenter).padding(top = 10.dp, start = 20.dp, end = 20.dp),
                    enter = scaleIn() + fadeIn(),
                    exit = scaleOut() + fadeOut(),
                ) {
                    Box(
                        Modifier.testTag("fit-note").background(Cream, CircleShape).border(3.dp, Sun, CircleShape)
                            .padding(horizontal = 14.dp, vertical = 8.dp),
                    ) { GameText(noteText, 15f, color = Outline) }
                }
            }

            Column(Modifier.padding(start = 14.dp, end = 14.dp, bottom = 8.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Accessory.all.chunked(4).forEach { row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        row.forEach { acc ->
                            val problem = WardrobeFit.problem(recipe.id, acc.id)
                            AccessoryTile(acc, problem == null, outfit[acc.slot] == acc.id, Modifier.weight(1f)) {
                                if (problem != null) {
                                    noteText = problem
                                    note = problem
                                } else {
                                    game.play("wardrobe")
                                    game.toggle(acc, recipe.id)
                                    wiggle++
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun AccessoryTile(acc: Accessory, fits: Boolean, worn: Boolean, modifier: Modifier, onClick: () -> Unit) {
    val shape = RoundedCornerShape(14.dp)
    Box(
        modifier.pressable(onClick, sound = false).testTag("wear-${acc.id}").semantics {
            contentDescription = when {
                !fits -> "${acc.name}. Doesn't fit this creature."
                worn -> "${acc.name}, wearing. Tap to take off."
                else -> acc.name
            }
        }.heightIn(min = 66.dp).background(if (worn) Sun else Cream, shape).border(3.dp, if (worn) Color.White else Grape, shape),
    ) {
        Column(
            Modifier.fillMaxWidth().padding(horizontal = 4.dp, vertical = 6.dp).alpha(if (fits) 1f else 0.38f),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Art(acc.art, Modifier.height(40.dp).fillMaxWidth(), maxPx = 150)
            GameText(acc.name, 11.5f, color = Outline, maxLines = 1)
        }
        if (worn && fits) {
            Icon(Icons.Filled.CheckCircle, null, Modifier.align(Alignment.TopEnd).padding(4.dp).size(18.dp)
                .background(Outline, CircleShape), tint = Lime)
        } else if (!fits) {
            Icon(Icons.Filled.Lock, null, Modifier.align(Alignment.TopEnd).padding(5.dp).size(14.dp), tint = Grape)
        }
    }
}
