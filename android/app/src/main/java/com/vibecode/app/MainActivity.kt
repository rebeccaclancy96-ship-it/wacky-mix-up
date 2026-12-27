package com.vibecode.app

import android.graphics.Color
import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import com.vibecode.app.data.GameViewModel
import com.vibecode.app.ui.WackyApp
import com.vibecode.app.ui.theme.AppTheme

class MainActivity : ComponentActivity() {
    private val game: GameViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.i(TAG, "onCreate")
        val bars = SystemBarStyle.dark(Color.TRANSPARENT)
        enableEdgeToEdge(statusBarStyle = bars, navigationBarStyle = bars)
        setContent { AppTheme { WackyApp(game) } }
    }

    override fun onStart() {
        super.onStart()
        game.setVisible(true)
    }

    override fun onStop() {
        game.setVisible(false)
        super.onStop()
    }

    private companion object {
        const val TAG = "MainActivity"
    }
}
