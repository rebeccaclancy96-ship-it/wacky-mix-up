package com.vibecode.app.ui.screens

import android.util.Log
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.DirectionsWalk
import androidx.compose.material.icons.automirrored.filled.VolumeUp
import androidx.compose.material.icons.filled.BackHand
import androidx.compose.material.icons.filled.Description
import androidx.compose.material.icons.filled.MusicNote
import androidx.compose.material.icons.filled.PhoneAndroid
import androidx.compose.material.icons.filled.WifiOff
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.vibecode.app.data.GameState
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.ui.Nav
import com.vibecode.app.ui.Routes
import com.vibecode.app.ui.components.Art
import com.vibecode.app.ui.components.GameScreen
import com.vibecode.app.ui.components.GameText
import com.vibecode.app.ui.components.TopBar
import com.vibecode.app.ui.components.WackyButton
import com.vibecode.app.ui.components.WoodenSign
import com.vibecode.app.ui.components.gameColumn
import com.vibecode.app.ui.theme.Cream
import com.vibecode.app.ui.theme.Lime
import com.vibecode.app.ui.theme.Outline
import com.vibecode.app.ui.theme.Sun
import com.vibecode.app.ui.theme.Violet

private const val PRIVACY_URL = "https://staticfiles.net/QUnfLx8Q4QCrwT_MokBuHUQxF-ULX0947YVwThW-wI4/p/n/privacy.html"

@Composable
fun SettingsScreen(game: GameViewModel, state: GameState, nav: Nav) {
    var gate by rememberSaveable { mutableStateOf(false) }
    var parent by rememberSaveable { mutableStateOf(false) }

    if (parent) {
        ParentArea(game, state) { parent = false }
        return
    }
    GameScreen("bg_collection") {
        Column(
            Modifier.gameColumn(520.dp).fillMaxSize().padding(horizontal = 14.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(14.dp),
        ) {
            TopBar({ nav.pop() })
            WoodenSign("Settings", 240.dp, 28f)
            val card = RoundedCornerShape(24.dp)
            Column(Modifier.fillMaxWidth().background(Cream, card).border(4.dp, Sun, card).padding(horizontal = 16.dp)) {
                ToggleRow("Music", Icons.Filled.MusicNote, state.musicOn, "music-toggle") { game.setMusic(it) }
                HorizontalDivider(color = Violet.copy(alpha = 0.25f))
                ToggleRow("Sound effects", Icons.AutoMirrored.Filled.VolumeUp, state.soundOn, "sound-toggle") { game.setSound(it) }
                HorizontalDivider(color = Violet.copy(alpha = 0.25f))
                ToggleRow("Calm motion", Icons.AutoMirrored.Filled.DirectionsWalk, state.calmMotion, "motion-toggle") { game.setCalm(it) }
            }
            WackyButton("How to Play", { nav.push(Routes.HOW_TO) }, Modifier.fillMaxWidth(), plate = "teal", height = 58.dp, textSize = 20f, tag = "how-to-play")
            WackyButton("Parent Area", { gate = true }, Modifier.fillMaxWidth(), plate = "purple", icon = "parent", height = 58.dp,
                textSize = 20f, tag = "parent-area-button")
        }
    }
    if (gate) {
        AdultGate(onDismiss = { gate = false }) {
            gate = false
            parent = true
        }
    }
}

@Composable
private fun ToggleRow(title: String, icon: ImageVector, on: Boolean, tag: String, onChange: (Boolean) -> Unit) {
    Row(
        Modifier.fillMaxWidth().heightIn(min = 60.dp).semantics(mergeDescendants = true) {},
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Icon(icon, null, tint = Outline)
        GameText(title, 19f, Modifier.weight(1f), color = Outline, align = TextAlign.Start)
        Switch(on, onChange, Modifier.testTag(tag), colors = SwitchDefaults.colors(checkedTrackColor = Lime, checkedThumbColor = Color.White))
    }
}

/** A simple grown-up question so children don't wander into the parent area. */
@Composable
private fun AdultGate(onDismiss: () -> Unit, onPass: () -> Unit) {
    var a by remember { mutableStateOf((6..9).random()) }
    var b by remember { mutableStateOf((6..9).random()) }
    var answer by remember { mutableStateOf("") }
    var wrong by remember { mutableStateOf(false) }
    fun check() {
        if (answer.toIntOrNull() == a * b) onPass() else {
            wrong = true
            answer = ""
            a = (6..9).random()
            b = (6..9).random()
        }
    }
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { GameText("Grown-ups only", 24f, color = Outline) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                GameText("To continue, what is $a × $b?", 18f, color = Outline)
                OutlinedTextField(
                    answer, { answer = it.filter(Char::isDigit).take(3) },
                    modifier = Modifier.fillMaxWidth().testTag("gate-answer"),
                    singleLine = true,
                    label = { GameText("Answer", 13f, color = Violet) },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number, imeAction = ImeAction.Done),
                    keyboardActions = KeyboardActions(onDone = { check() }),
                )
                if (wrong) GameText("Not quite. Try again!", 15f, color = Color(0xFFC62828))
            }
        },
        confirmButton = {
            Button({ check() }, Modifier.testTag("gate-continue"), colors = ButtonDefaults.buttonColors(Violet, Color.White)) {
                GameText("Continue", 16f)
            }
        },
        dismissButton = { TextButton(onDismiss) { GameText("Cancel", 16f, color = Violet) } },
    )
}

@Composable
private fun ParentArea(game: GameViewModel, state: GameState, onDone: () -> Unit) {
    BackHandler(onBack = onDone)
    var confirm by rememberSaveable { mutableStateOf(false) }
    val uri = LocalUriHandler.current
    GameScreen("bg_collection") {
        Column(
            Modifier.gameColumn(520.dp).fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 14.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            TopBar(onDone)
            WoodenSign("Parent Area", 250.dp, 24f)
            val card = RoundedCornerShape(24.dp)
            val cardModifier = Modifier.fillMaxWidth().background(Cream, card).border(4.dp, Sun, card).padding(16.dp)
            Column(cardModifier, verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Line(Icons.Filled.WifiOff, "Wacky Mix-Up! works completely offline.")
                Line(Icons.Filled.BackHand, "No ads, accounts, purchases or tracking.")
                Line(Icons.Filled.PhoneAndroid, "Progress is saved only on this device.")
                TextButton({
                    try {
                        uri.openUri(PRIVACY_URL)
                    } catch (e: Exception) {
                        Log.e("Settings", "no browser to open privacy policy", e)
                    }
                }, Modifier.testTag("privacy-policy-link")) {
                    Icon(Icons.Filled.Description, null, Modifier.padding(end = 8.dp).size(22.dp), tint = Violet)
                    GameText("Privacy Policy", 17f, color = Violet)
                }
            }
            Column(cardModifier, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                GameText("Creatures discovered: ${state.discovered.size}", 17f, color = Outline)
                GameText("Bubbles popped: ${state.bubblePops}", 17f, color = Outline)
                TextButton({ confirm = true }, Modifier.testTag("reset-game")) { GameText("Reset game…", 17f, color = Color(0xFFC62828)) }
            }
        }
    }
    if (confirm) {
        AlertDialog(
            onDismissRequest = { confirm = false },
            title = { GameText("Erase all creatures and outfits?", 21f, color = Outline) },
            confirmButton = {
                TextButton({
                    game.resetAll()
                    confirm = false
                    onDone()
                }, Modifier.testTag("erase-everything")) { GameText("Erase everything", 16f, color = Color(0xFFC62828)) }
            },
            dismissButton = { TextButton({ confirm = false }) { GameText("Cancel", 16f, color = Violet) } },
        )
    }
}

@Composable
private fun Line(icon: ImageVector, text: String) {
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.CenterVertically) {
        Icon(icon, null, tint = Violet)
        GameText(text, 16f, Modifier.weight(1f), color = Outline, align = TextAlign.Start)
    }
}

@Composable
fun HowToPlayScreen(nav: Nav) {
    val steps = listOf(
        Triple("Pick two items", "icon_lab", "Choose any two different ingredients in the lab."),
        Triple("Mix it up", "lab_mixing-burst", "Press Mix It Up! and watch the machine go."),
        Triple("Meet your creature", "cr_special-donut__penguin", "Play with it, dress it up and collect them all!"),
    )
    GameScreen("bg_collection") {
        Column(Modifier.gameColumn(520.dp).fillMaxSize().padding(horizontal = 14.dp), horizontalAlignment = Alignment.CenterHorizontally) {
            TopBar({ nav.pop() })
            WoodenSign("How to Play", 260.dp, 28f)
            Column(
                Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(vertical = 10.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp),
            ) {
                steps.forEachIndexed { i, (title, art, text) ->
                    val card = RoundedCornerShape(24.dp)
                    Row(
                        Modifier.fillMaxWidth().background(Cream, card).border(4.dp, Sun, card).padding(14.dp)
                            .semantics(mergeDescendants = true) {},
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(14.dp),
                    ) {
                        Art(art, Modifier.size(82.dp), maxPx = 300)
                        Column(Modifier.weight(1f)) {
                            GameText("${i + 1}. $title", 21f, color = Outline, align = TextAlign.Start)
                            GameText(text, 16f, color = Violet, align = TextAlign.Start)
                        }
                    }
                }
            }
            Spacer(Modifier.size(4.dp))
            WackyButton("Let's Play!", { nav.replace(Routes.LAB) }, Modifier.fillMaxWidth().padding(bottom = 12.dp),
                icon = "play", height = 70.dp, textSize = 28f, tag = "how-to-lets-play")
        }
    }
}
