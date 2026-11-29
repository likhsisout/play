package com.resonance.player.resonance

import android.content.Context
import android.os.Bundle
import com.ryanheise.audioservice.AudioServiceFragmentActivity

class MainActivity : AudioServiceFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Ensure small notification icon uses the monochrome vector icon,
        // preventing Android from displaying a solid square adaptive launcher icon.
        val prefs = applicationContext.getSharedPreferences("audio_service_preferences", Context.MODE_PRIVATE)
        prefs.edit().putString("androidNotificationIcon", "drawable/ic_music_notification").apply()

        prefs.registerOnSharedPreferenceChangeListener { sp, key ->
            if (key == "androidNotificationIcon" && sp.getString(key, null) == "mipmap/ic_launcher") {
                sp.edit().putString("androidNotificationIcon", "drawable/ic_music_notification").apply()
            }
        }
    }
}

