package com.vibecode.app.ui.components

import androidx.activity.compose.BackHandler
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
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.unit.dp
import com.vibecode.app.ui.theme.Night
import com.vibecode.app.ui.theme.Sun

@Composable
fun LegendaryBadge() {
    Box(
        Modifier
            .background(Brush.verticalGradient(listOf(Sun, Color(0xFFFF8A1F))), CircleShape)
            .border(2.dp, Color.White, CircleShape)
            .padding(horizontal = 12.dp, vertical = 4.dp),
    ) { GameText("★ LEGENDARY ★", 13f, color = com.vibecode.app.ui.theme.Outline) }
}

/** Friendly empty state for the playground and wardrobe before the first creature. */
@Composable
fun NoCreaturesYet(title: String, onBack: () -> Unit, onLab: () -> Unit) {
    GameScreen("bg_collection") {
        Column(Modifier.gameColumn(520.dp).fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally) {
            TopBar(onBack)
            WoodenSign(title, 220.dp, 24f)
            Spacer(Modifier.weight(1f))
            Art("frame_mystery-card", Modifier.width(150.dp).height(180.dp))
            OutlinedText("Let's make your first Wacky Creature!", 30f, Modifier.padding(horizontal = 24.dp, vertical = 12.dp))
            GameText("Mix two ingredients in the lab to meet someone new.", 17f, Modifier.padding(horizontal = 36.dp))
            Spacer(Modifier.weight(1f))
            WackyButton("Go to the Lab", onLab, Modifier.fillMaxWidth().padding(start = 30.dp, end = 30.dp, bottom = 24.dp),
                plate = "lime", icon = "lab", height = 74.dp, textSize = 28f, tag = "go-to-lab-button")
        }
    }
}

/** Joyful one-time trophy reveal, shown when the 70th creature is discovered. */
@Composable
fun TrophyReveal(calm: Boolean, onSound: () -> Unit, onVisit: () -> Unit, onClose: () -> Unit) {
    BackHandler(onBack = onClose)
    val shown = remember { Animatable(0.2f) }
    LaunchedEffect(Unit) {
        onSound()
        shown.animateTo(1f, spring(dampingRatio = 0.5f, stiffness = 120f))
    }
    val bob by rememberInfiniteTransition(label = "trophy").animateFloat(
        -3f, 3f, infiniteRepeatable(tween(1400), RepeatMode.Reverse), label = "bob",
    )
    Box(
        Modifier.fillMaxSize()
            .background(Brush.verticalGradient(listOf(Color(0xFF3A1A78), Night)))
            .background(Brush.radialGradient(listOf(Sun.copy(alpha = 0.45f), Color.Transparent)))
            .pointerInput(Unit) {},
    ) {
        Confetti(calm)
        Column(
            Modifier.fillMaxSize().safeDrawingPadding(),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Spacer(Modifier.weight(1f))
            OutlinedText("You did it!", 44f, fill = Sun, width = 4.dp)
            Art("reward_golden_laboratory_trophy", Modifier.size(280.dp).graphicsLayer {
                scaleX = shown.value
                scaleY = shown.value
                rotationZ = if (calm) 0f else bob
            }, "Golden Laboratory Trophy")
            GameText("All 70 Wacky creatures discovered! You've unlocked the Legendary Laboratory!", 22f,
                Modifier.padding(horizontal = 28.dp))
            Spacer(Modifier.weight(1f))
            WackyButton("Visit the Legendary Lab", onVisit, Modifier.gameColumn().padding(horizontal = 24.dp),
                icon = "lab", height = 70.dp, tag = "trophy-visit-button")
            WackyButton("Keep Playing", onClose, Modifier.gameColumn(440.dp).padding(start = 60.dp, end = 60.dp, bottom = 18.dp),
                plate = "purple", height = 54.dp, textSize = 20f, tag = "trophy-close-button")
        }
    }
}
