package com.vibecode.app.ui.screens

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.grid.rememberLazyGridState
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Catalogue
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Lime
import com.vibecode.app.ui.theme.Magenta
import com.vibecode.app.ui.theme.Orange
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sky
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet

private val chipColors = listOf(Sun, Grape, Sky, Lime, Orange, Magenta, Sky, Lime)

@Composable
fun IngredientPicker(allowed: Set<String>, onClose: () -> Unit, onPick: (String) -> Unit) {
    BackHandler(onBack = onClose)
    val groups = Catalogue.groupOrder.filter { g -> Catalogue.ingredients.any { it.group == g && it.id in allowed } }
    var chosen by rememberSaveable { mutableStateOf("") }
    val group = chosen.takeIf { it in groups } ?: groups.firstOrNull().orEmpty()

    Box(Modifier.fillMaxSize().pointerInput(Unit) {}) {
        GameScreen("bg_ingredients") {
            Column(Modifier.gameColumn(600.dp).fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally) {
                TopBar(onClose)
                WoodenSign("Pick Your Ingredients", 250.dp, 20f)
                LazyRow(
                    contentPadding = PaddingValues(horizontal = 16.dp, vertical = 4.dp),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    itemsIndexed(groups, key = { _, g -> g }) { index, g ->
                        val on = g == group
                        Box(
                            Modifier.pressable({ chosen = g }).semantics { selected = on }.height(44.dp)
                                .background(if (on) chipColors[index % chipColors.size] else Violet, CircleShape)
                                .border(2.5.dp, if (on) androidx.compose.ui.graphics.Color.White else Grape, CircleShape)
                                .padding(horizontal = 16.dp),
                            contentAlignment = Alignment.Center,
                        ) {
                            GameText(g, 15f, color = if (on && chipColors[index % chipColors.size] != Grape) Outline else androidx.compose.ui.graphics.Color.White)
                        }
                    }
                }
                key(group) {
                    LazyVerticalGrid(
                        columns = GridCells.Adaptive(96.dp),
                        state = rememberLazyGridState(),
                        modifier = Modifier.weight(1f).testTag("ingredient-grid"),
                        contentPadding = PaddingValues(start = 14.dp, end = 14.dp, top = 8.dp, bottom = 24.dp),
                        horizontalArrangement = Arrangement.spacedBy(10.dp),
                        verticalArrangement = Arrangement.spacedBy(10.dp),
                    ) {
                        items(Catalogue.ingredients.filter { it.group == group && it.id in allowed }, key = { it.id }) { ing ->
                            Box(
                                Modifier.aspectRatio(0.9f).pressable({ onPick(ing.id) }, sound = false)
                                    .testTag("ingredient-${ing.id}").semantics { contentDescription = ing.name },
                            ) {
                                Art("frame_ingredient-card", Modifier.fillMaxSize(), scale = androidx.compose.ui.layout.ContentScale.FillBounds, maxPx = 400)
                                Column(
                                    Modifier.fillMaxSize().padding(start = 12.dp, end = 12.dp, top = 12.dp, bottom = 14.dp),
                                    horizontalAlignment = Alignment.CenterHorizontally,
                                ) {
                                    Art(ing.art, Modifier.weight(1f).fillMaxWidth(), maxPx = 200)
                                    GameText(ing.name, 14f, color = Outline, maxLines = 1)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
