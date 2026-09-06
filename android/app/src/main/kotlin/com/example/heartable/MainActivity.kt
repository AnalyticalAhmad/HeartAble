package com.example.heartable

import android.app.NotificationChannel
import android.app.NotificationManager
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Keep the gesture-navigation area visually continuous with the app's
        // white bottom controls on physical Android devices.
        window.navigationBarColor = Color.WHITE
        window.isNavigationBarContrastEnforced = false
        WindowInsetsControllerCompat(window, window.decorView)
            .isAppearanceLightNavigationBars = true

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "heartable_updates",
                "HeartAble updates",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = "Messages, proposals, matches, and account updates"
                enableVibration(true)
            }
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }
}
