package com.example.shopping

import android.content.Context
import android.os.BatteryManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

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
                    "readDeviceInfo" -> {
                        if (!preferences.getBoolean("deviceInfo", false)) {
                            result.error("CONSENT_REQUIRED", "Device information consent is disabled.", null)
                        } else {
                            val installationId = preferences.getString("installationId", null)
                                ?: UUID.randomUUID().toString().also {
                                    preferences.edit().putString("installationId", it).apply()
                                }
                            result.success(
                                mapOf(
                                    "installationId" to installationId,
                                    "manufacturer" to Build.MANUFACTURER,
                                    "model" to Build.MODEL
                                )
                            )
                        }
                    }
                    "readBatteryPercent" -> {
                        if (!preferences.getBoolean("batteryStatus", false)) {
                            result.error("CONSENT_REQUIRED", "Battery consent is disabled.", null)
                        } else {
                            val manager = getSystemService(BATTERY_SERVICE) as BatteryManager
                            val level = manager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                            if (level !in 0..100) {
                                result.error("BATTERY_UNAVAILABLE", "Battery level is unavailable.", null)
                            } else {
                                result.success(level)
                            }
                        }
                    }
                    "clearConsent" -> {
                        // Preserve the app-scoped installation ID; clear only consent flags.
                        preferences.edit()
                            .remove("deviceInfo")
                            .remove("batteryStatus")
                            .remove("selectedContacts")
                            .remove("notificationMetadata")
                            .apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
