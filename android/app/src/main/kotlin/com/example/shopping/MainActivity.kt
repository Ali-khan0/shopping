package com.example.shopping

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.shopping/privacy"
    private val preferencesName = "privacy_consent"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                val preferences = getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
                when (call.method) {
                    "loadConsent" -> {
                        result.success(
                            mapOf(
                                "deviceInfo" to preferences.getBoolean("deviceInfo", false),
                                "batteryStatus" to preferences.getBoolean("batteryStatus", false),
                                "selectedContacts" to preferences.getBoolean("selectedContacts", false),
                                "notificationMetadata" to preferences.getBoolean("notificationMetadata", false)
                            )
                        )
                    }
                    "saveConsent" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<Boolean>("value")
                        val allowedKeys = setOf(
                            "deviceInfo", "batteryStatus",
                            "selectedContacts", "notificationMetadata"
                        )
                        if (key == null || value == null || key !in allowedKeys) {
                            result.error("INVALID_CONSENT", "Invalid consent setting.", null)
                        } else {
                            preferences.edit().putBoolean(key, value).apply()
                            result.success(null)
                        }
                    }
                    "clearConsent" -> {
                        preferences.edit().clear().apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
