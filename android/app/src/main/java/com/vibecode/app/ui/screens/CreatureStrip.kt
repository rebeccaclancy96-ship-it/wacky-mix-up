package com.vibecode.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.GameState
import com.vibecode.app.ui.components.CreatureView
import com.vibecode.app.ui.components.pressable
import com.vibecode.app.ui.theme.Grape
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet

/** Horizontal picker of discovered creatures, shared by Playground and Dress Up. */
@Composable
fun CreatureStrip(state: GameState, onSelect: (String) -> Unit) {
    val unlocked = state.unlocked
    val activeId = state.active?.id
    val start = unlocked.indexOfFirst { it.id == activeId }.coerceAtLeast(0)
    LazyRow(
        state = rememberLazyListState((start - 2).coerceAtLeast(0)),
        modifier = Modifier.height(80.dp),
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 3.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        items(unlocked, key = { it.id }) { r ->
            val on = r.id == activeId
            val shape = RoundedCornerShape(16.dp)
            Box(
                Modifier.pressable({ onSelect(r.id) })
                    .testTag("pick-${r.id}")
                    .semantics {
                        contentDescription = r.name
                        selected = on
                    }
                    .background(if (on) Sun else Violet, shape)
                    .border(3.dp, if (on) Color.White else Grape, shape)
                    .padding(6.dp),
            ) { CreatureView(r, 60.dp, outfit = state.outfit(r.id)) }
        }
    }
}
