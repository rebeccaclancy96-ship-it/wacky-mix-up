package com.vibecode.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.Catalogue
import com.vibecode.app.data.GameState
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.CreatureView
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.LegendaryBadge
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Cream
import com.vibecode.app.ui.theme.Lime
import com.vibecode.app.ui.theme.Night
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun

@Composable
fun CollectionScreen(state: GameState, nav: Nav) {
    val total = Catalogue.playable.size
    val found = state.featuredFound
    GameScreen("bg_collection") {
        Column(Modifier.gameColumn(600.dp).fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally) {
            TopBar({ nav.pop() })
            WoodenSign("My Creatures", 230.dp, 24f)
            GameText("$found of $total creatures discovered!", 19f, Modifier.testTag("discovered-count"))
            Box(
                Modifier.padding(horizontal = 60.dp, vertical = 6.dp).fillMaxWidth().height(14.dp)
                    .background(Night, CircleShape).border(2.dp, Outline, CircleShape),
            ) {
                Box(
                    Modifier.fillMaxHeight().fillMaxWidth(found.toFloat() / total.coerceAtLeast(1))
                        .background(Brush.horizontalGradient(listOf(Lime, Sun)), CircleShape),
                )
            }
            RewardBar(state.trophyAwarded) { nav.push(Routes.LEGEND_LAB) }

            LazyVerticalGrid(
                columns = GridCells.Adaptive(96.dp),
                modifier = Modifier.weight(1f).testTag("creature-grid"),
                contentPadding = PaddingValues(start = 26.dp, end = 26.dp, top = 8.dp, bottom = 24.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                items(Catalogue.playable, key = { it.id }) { r ->
                    if (r.id in state.discovered) {
                        Box(
                            Modifier.aspectRatio(0.86f).pressable({ nav.push(Routes.detail(r.id)) })
                                .testTag("creature-${r.id}").semantics { contentDescription = r.name },
                        ) {
                            Art("frame_creature-card", Modifier.fillMaxSize(), scale = androidx.compose.ui.layout.ContentScale.FillBounds, maxPx = 400)
                            Column(
                                Modifier.fillMaxSize().padding(start = 9.dp, end = 9.dp, top = 8.dp, bottom = 15.dp),
                                horizontalAlignment = Alignment.CenterHorizontally,
                            ) {
                                BoxWithConstraints(Modifier.weight(1f).fillMaxWidth(), contentAlignment = Alignment.Center) {
                                    CreatureView(r, minOf(maxWidth, maxHeight), outfit = state.outfit(r.id))
                                }
                                GameText(r.name, 13f, color = Outline, maxLines = 1)
                            }
                        }
                    } else {
                        Box(
                            Modifier.aspectRatio(0.86f).semantics {
                                contentDescription = "Mystery creature ${r.featuredNumber}, not discovered yet"
                            },
                            contentAlignment = Alignment.Center,
                        ) {
                            Art("frame_mystery-card", Modifier.fillMaxSize(), maxPx = 400)
                        }
                    }
                }
                val legend = state.legendary
                if (state.trophyAwarded) {
                    item(span = { GridItemSpan(maxLineSpan) }) {
                        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            GameText("Legendary bonus: ${if (legend == null) 0 else 1} of 1", 17f, Modifier.testTag("legendary-bonus"))
                            if (legend != null) {
                                val shape = RoundedCornerShape(20.dp)
                                Row(
                                    Modifier.fillMaxWidth().pressable({ nav.push(Routes.detail(legend.id)) })
                                        .testTag("legendary-card").background(Cream, shape).border(3.dp, Sun, shape).padding(10.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                                ) {
                                    CreatureView(legend.recipe, 84.dp, outfit = state.outfit(legend.id))
                                    Column {
                                        LegendaryBadge()
                                        GameText(legend.name, 20f, color = Outline)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

/** A mystery reward until all are found, then the golden trophy linked to the secret laboratory. */
@Composable
private fun RewardBar(awarded: Boolean, onOpen: () -> Unit) {
    if (awarded) {
        Row(
            Modifier.padding(horizontal = 32.dp).fillMaxWidth().pressable(onOpen).testTag("trophy-button")
                .background(Sun, CircleShape).border(3.dp, Color.White, CircleShape).padding(horizontal = 16.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Art("reward_golden_laboratory_trophy", Modifier.size(44.dp), maxPx = 150)
            Column(Modifier.weight(1f)) {
                GameText("Golden Laboratory Trophy", 15f, color = Outline, align = TextAlign.Start)
                GameText("Enter the Legendary Laboratory", 12f, color = Outline, align = TextAlign.Start)
            }
            GameText("›", 26f, Modifier.width(16.dp), color = Outline)
        }
    } else {
        Box(Modifier.background(Night.copy(alpha = 0.75f), CircleShape).padding(horizontal = 14.dp, vertical = 7.dp).testTag("mystery-reward")) {
            GameText("Find all 70 to unlock a secret reward!", 14f)
        }
    }
}
