package com.vibecode.app.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import com.vibecode.app.R

/** Chunky display lettering used for every title, button and caption. */
val Lilita = FontFamily(Font(R.font.lilita_one))

private fun TextStyle.game() = copy(fontFamily = Lilita)

val AppTypography = Typography().run {
    copy(
        headlineSmall = headlineSmall.game(),
        titleLarge = titleLarge.game(),
        titleMedium = titleMedium.game(),
        bodyLarge = bodyLarge.game(),
        bodyMedium = bodyMedium.game(),
        labelLarge = labelLarge.game(),
    )
}
