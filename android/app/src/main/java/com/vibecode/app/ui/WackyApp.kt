package com.vibecode.app.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.testTagsAsResourceId
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.ui.components.LocalTapSound
import com.vibecode.app.ui.screens.CollectionScreen
import com.vibecode.app.ui.screens.DetailScreen
import com.vibecode.app.ui.screens.DressUpScreen
import com.vibecode.app.ui.screens.HomeScreen
import com.vibecode.app.ui.screens.HowToPlayScreen
import com.vibecode.app.ui.screens.LabScreen
import com.vibecode.app.ui.screens.LegendaryLabScreen
import com.vibecode.app.ui.screens.LegendaryRevealScreen
import com.vibecode.app.ui.screens.PlaygroundScreen
import com.vibecode.app.ui.screens.RevealScreen
import com.vibecode.app.ui.screens.SettingsScreen

object Routes {
    const val HOME = "home"
    const val COLLECTION = "collection"
    const val PLAYGROUND = "playground"
    const val DRESS_UP = "dressup"
    const val SETTINGS = "settings"
    const val HOW_TO = "howto"
    const val LEGEND_LAB = "legendlab"
    const val LAB = "lab"
    fun reveal(id: String, isNew: Boolean) = "reveal/$id/$isNew"
    fun detail(id: String) = "detail/$id"
    fun legendReveal(first: Boolean) = "legendreveal/$first"
}

class Nav(private val controller: NavHostController) {
    fun push(route: String) = controller.navigate(route) { launchSingleTop = true }
    fun pop() {
        if (controller.previousBackStackEntry != null) controller.popBackStack()
    }
    fun home() {
        controller.popBackStack(Routes.HOME, inclusive = false)
    }
    fun replace(route: String) {
        val current = controller.currentDestination?.id ?: return push(route)
        controller.navigate(route) { popUpTo(current) { inclusive = true } }
    }
}

@Composable
fun WackyApp(game: GameViewModel) {
    val state by game.state.collectAsStateWithLifecycle()
    val controller = rememberNavController()
    val nav = Nav(controller)

    CompositionLocalProvider(LocalTapSound provides { game.play("tap") }) {
        Box(Modifier.fillMaxSize().semantics { testTagsAsResourceId = true }) {
            NavHost(controller, startDestination = Routes.HOME) {
                composable(Routes.HOME) { HomeScreen(game, state, nav) }
                composable(Routes.LAB) { LabScreen(game, state, nav) }
                composable(
                    "reveal/{id}/{isNew}",
                    arguments = listOf(navArgument("isNew") { type = NavType.BoolType }),
                ) { entry ->
                    RevealScreen(game, state, nav, entry.arguments?.getString("id").orEmpty(), entry.arguments?.getBoolean("isNew") == true)
                }
                composable(Routes.COLLECTION) { CollectionScreen(state, nav) }
                composable("detail/{id}") { DetailScreen(game, state, nav, it.arguments?.getString("id").orEmpty()) }
                composable(Routes.PLAYGROUND) { PlaygroundScreen(game, state, nav) }
                composable(Routes.DRESS_UP) { DressUpScreen(game, state, nav) }
                composable(Routes.SETTINGS) { SettingsScreen(game, state, nav) }
                composable(Routes.HOW_TO) { HowToPlayScreen(nav) }
                composable(Routes.LEGEND_LAB) { LegendaryLabScreen(game, state, nav) }
                composable(
                    "legendreveal/{first}",
                    arguments = listOf(navArgument("first") { type = NavType.BoolType }),
                ) { LegendaryRevealScreen(game, state, nav, it.arguments?.getBoolean("first") == true) }
            }
        }
    }
}
