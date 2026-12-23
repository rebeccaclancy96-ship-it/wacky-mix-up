package com.vibecode.app.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.Density

private val Scheme = darkColorScheme(
    primary = Sun,
    onPrimary = Outline,
    secondary = Lime,
    onSecondary = Outline,
    background = Night,
    surface = Cream,
    onSurface = Outline,
    onSurfaceVariant = Violet,
    surfaceContainer = Cream,
    surfaceContainerHigh = Cream,
    surfaceContainerLow = Cream,
)

@Composable
fun AppTheme(content: @Composable () -> Unit) {
    val density = LocalDensity.current
    // The game screens are fitted to the artwork, so very large text is capped.
    CompositionLocalProvider(LocalDensity provides Density(density.density, density.fontScale.coerceAtMost(1.25f))) {
        MaterialTheme(colorScheme = Scheme, typography = AppTypography, content = content)
    }
}
