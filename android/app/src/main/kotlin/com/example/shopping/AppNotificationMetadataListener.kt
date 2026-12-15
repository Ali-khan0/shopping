package com.example.shopping

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

/// Stores only the posting app label and timestamp. Notification text,
/// title, extras, sender, and message bodies are deliberately never accessed.
class AppNotificationMetadataListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn == null) return
        val preferences = getSharedPreferences("privacy_consent", MODE_PRIVATE)
        if (!preferences.getBoolean("notificationMetadata", false)) return

        val packageName = sbn.packageName ?: return
        val appName = try {
            val app = packageManager.getApplicationInfo(packageName, 0)
            packageManager.getApplicationLabel(app).toString()
        } catch (_: Exception) {
            packageName
        }

        synchronized(this) {
            val events = try {
                JSONArray(PrivacyVault.decrypt(preferences.getString("notificationMetadataEvents", null)))
            } catch (_: Exception) {
                JSONArray()
            }
            events.put(JSONObject()
                .put("appName", appName)
                .put("packageName", packageName)
                .put("postedAt", sbn.postTime))
            while (events.length() > 100) events.remove(0)
            if (!preferences.getBoolean("notificationMetadata", false)) return
            try {
                preferences.edit()
                    .putString("notificationMetadataEvents", PrivacyVault.encrypt(events.toString()))
                    .apply()
            } catch (_: Exception) {
                // Fail closed if encrypted storage is unavailable on this device.
            }
        }
    }
}
