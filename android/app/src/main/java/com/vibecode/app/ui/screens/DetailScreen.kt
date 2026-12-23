package com.vibecode.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AutoFixHigh
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.Restaurant
import androidx.compose.material.icons.filled.Science
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Catalogue
import com.vibecode.app.data.Flavour
import com.vibecode.app.data.GameState
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.data.Legendary
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.CreatureView
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.LegendaryBadge
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WackyButton
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.theme.Cream
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Magenta
import com.vibecode.app.ui.theme.Orange
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun

@Composable
fun DetailScreen(game: GameViewModel, state: GameState, nav: Nav, id: String) {
    val recipe = Catalogue.anyRecipe(id)
    GameScreen("bg_collection") {
        Column(Modifier.gameColumn().fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally) {
            TopBar({ nav.pop() })
            if (recipe != null && state.isUnlocked(id)) {
                Column(
                    Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp).padding(bottom = 24.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    WoodenSign(recipe.name, 280.dp, 26f)
                    CreatureView(recipe, 240.dp, outfit = state.outfit(id))
                    val legend = Legendary.find(id)
                    if (legend != null) LegendaryBadge()
                    val card = RoundedCornerShape(24.dp)
                    Column(
                        Modifier.fillMaxWidth().background(Cream, card).border(4.dp, Sun, card).padding(16.dp),
                        verticalArrangement = Arrangement.spacedBy(10.dp),
                    ) {
                        if (legend != null) {
                            Fact(Icons.Filled.Favorite, Magenta, "PERSONALITY", legend.personality)
                            Fact(Icons.Filled.Restaurant, Orange, "FAVOURITE SNACK", legend.snack)
                            Fact(Icons.Filled.AutoFixHigh, Grape, "SPECIAL ABILITY", legend.abilityName)
                        } else {
                            Fact(Icons.Filled.Favorite, Magenta, "PERSONALITY", Flavour.personality(recipe))
                            Fact(Icons.Filled.Restaurant, Orange, "FAVOURITE SNACK", Flavour.snack(recipe))
                            Fact(Icons.Filled.Star, Color(0xFFE0A800), "FUN FACT", recipe.funFact)
                            Catalogue.parts(recipe)?.let { (x, y) -> Fact(Icons.Filled.Science, Grape, "RECIPE", "${x.name} + ${y.name}") }
                        }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        WackyButton("Play", {
                            game.select(id)
                            nav.push(Routes.PLAYGROUND)
                        }, Modifier.weight(1f), plate = "blue", icon = "playground", height = 58.dp, textSize = 20f, tag = "detail-play")
                        WackyButton("Dress Up", {
                            game.select(id)
                            nav.push(Routes.DRESS_UP)
                        }, Modifier.weight(1f), plate = "lime", icon = "dress-up", height = 58.dp, textSize = 20f, tag = "detail-dress-up")
                    }
                }
            }
        }
    }
}

@Composable
private fun Fact(icon: ImageVector, color: Color, title: String, text: String) {
    Row(Modifier.fillMaxWidth().semantics(mergeDescendants = true) {}, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        Box(Modifier.size(34.dp), contentAlignment = Alignment.Center) { Icon(icon, null, tint = color) }
        Column(Modifier.weight(1f)) {
            GameText(title, 12f, color = Grape, align = TextAlign.Start)
            GameText(text, 17f, color = Outline, align = TextAlign.Start)
        }
    }
}
