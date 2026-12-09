package dev.supernova.novanet

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import dev.supernova.novanet.ui.NovaNetApp
import dev.supernova.novanet.ui.theme.NovaNETTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(0xFF09070E.toInt()),
            navigationBarStyle = SystemBarStyle.dark(0xFF09070E.toInt())
        )
        setContent {
            NovaNETTheme {
                NovaNetApp()
            }
        }
    }
}
