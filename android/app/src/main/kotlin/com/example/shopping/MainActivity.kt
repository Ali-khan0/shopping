package com.example.shopping

import android.app.Activity
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.provider.ContactsContract
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.shopping/privacy"
    private val preferencesName = "privacy_consent"
    private var pendingContactResult: MethodChannel.Result? = null
    private val contactPickerRequest = 7401
    private var incomingSharedText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        captureSharedText(intent)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                val preferences = getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
                when (call.method) {
                    "loadConsent" -> {
                        result.success(mapOf(
                            "deviceInfo" to preferences.getBoolean("deviceInfo", false),
                            "batteryStatus" to preferences.getBoolean("batteryStatus", false),
                            "selectedContacts" to preferences.getBoolean("selectedContacts", false),
                            "sharedMessages" to preferences.getBoolean("sharedMessages", false),
                            "notificationMetadata" to preferences.getBoolean("notificationMetadata", false)
                        ))
                    }
                    "saveConsent" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<Boolean>("value")
                        val allowedKeys = setOf("deviceInfo", "batteryStatus", "selectedContacts", "sharedMessages", "notificationMetadata")
                        if (key == null || value == null || key !in allowedKeys) {
                            result.error("INVALID_CONSENT", "Invalid consent setting.", null)
                        } else {
                            val editor = preferences.edit().putBoolean(key, value)
                            if (key == "sharedMessages" && !value) {
                                incomingSharedText = null
                                editor.putString("sharedMessagesList", PrivacyVault.encrypt("[]"))
                            }
                            if (key == "deviceInfo" && !value) {
                                editor.remove("installationIdEncrypted")
                                editor.remove("installationId")
                            }
                            editor.apply()
                            result.success(null)
                        }
                    }
                    "readDeviceInfo" -> {
                        if (!preferences.getBoolean("deviceInfo", false)) {
                            result.error("CONSENT_REQUIRED", "Device information consent is disabled.", null)
                        } else {
                            val encryptedId = preferences.getString("installationIdEncrypted", null)
                            val installationId = if (encryptedId == null) {
                                UUID.randomUUID().toString().also {
                                    preferences.edit()
                                        .putString("installationIdEncrypted", PrivacyVault.encrypt(it))
                                        .apply()
                                }
                            } else {
                                PrivacyVault.decrypt(encryptedId)
                            }
                            result.success(mapOf(
                                "installationId" to installationId,
                                "manufacturer" to Build.MANUFACTURER,
                                "model" to Build.MODEL
                            ))
                        }
                    }
                    "readBatteryPercent" -> {
                        if (!preferences.getBoolean("batteryStatus", false)) {
                            result.error("CONSENT_REQUIRED", "Battery consent is disabled.", null)
                        } else {
                            val manager = getSystemService(BATTERY_SERVICE) as BatteryManager
                            val level = manager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
                            if (level !in 0..100) result.error("BATTERY_UNAVAILABLE", "Battery level is unavailable.", null)
                            else result.success(level)
                        }
                    }
                    "pickPhoneContact" -> {
                        if (!preferences.getBoolean("selectedContacts", false)) {
                            result.error("CONSENT_REQUIRED", "Contact consent is disabled.", null)
                        } else if (pendingContactResult != null) {
                            result.error("PICKER_BUSY", "The contact picker is already open.", null)
                        } else {
                            pendingContactResult = result
                            try {
                                val intent = Intent(Intent.ACTION_PICK, ContactsContract.CommonDataKinds.Phone.CONTENT_URI)
                                startActivityForResult(intent, contactPickerRequest)
                            } catch (error: Exception) {
                                pendingContactResult = null
                                result.error("CONTACT_PICKER_UNAVAILABLE", error.message, null)
                            }
                        }
                    }
                    "getIncomingSharedMessage" -> result.success(incomingSharedText)
                    "saveSharedMessage" -> {
                        if (!preferences.getBoolean("sharedMessages", false)) {
                            result.error("CONSENT_REQUIRED", "Shared-message consent is disabled.", null)
                        } else {
                            val text = call.argument<String>("text")?.trim()
                            if (text.isNullOrEmpty() || text.length > 20000 || text != incomingSharedText?.trim()) {
                                result.error("INVALID_SHARED_MESSAGE", "Review the currently shared message before saving.", null)
                            } else {
                                try {
                                    val messages = JSONArray(PrivacyVault.decrypt(preferences.getString("sharedMessagesList", null)))
                                    if (messages.length() >= 100) {
                                        result.error("QUEUE_FULL", "The local message list is full. Clear older entries first.", null)
                                    } else {
                                        messages.put(JSONObject().put("text", text).put("savedAt", System.currentTimeMillis()))
                                        preferences.edit().putString("sharedMessagesList", PrivacyVault.encrypt(messages.toString())).apply()
                                        incomingSharedText = null
                                        result.success(null)
                                    }
                                } catch (error: Exception) {
                                    result.error("MESSAGE_SAVE_FAILED", error.message, null)
                                }
                            }
                        }
                    }
                    "readSharedMessages" -> {
                        if (!preferences.getBoolean("sharedMessages", false)) {
                            result.error("CONSENT_REQUIRED", "Shared-message consent is disabled.", null)
                        } else {
                            result.success(PrivacyVault.decrypt(preferences.getString("sharedMessagesList", null)))
                        }
                    }
                    "clearSharedMessages" -> {
                        incomingSharedText = null
                        preferences.edit().putString("sharedMessagesList", PrivacyVault.encrypt("[]")).apply()
                        result.success(null)
                    }
                    "clearSelectedContacts" -> {
                        preferences.edit().putString("selectedContactsList", PrivacyVault.encrypt("[]")).apply()
                        result.success(null)
                    }
                    "readSelectedContacts" -> {
                        if (!preferences.getBoolean("selectedContacts", false)) {
                            result.error("CONSENT_REQUIRED", "Contact consent is disabled.", null)
                        } else {
                            result.success(PrivacyVault.decrypt(preferences.getString("selectedContactsList", null)))
                        }
                    }
                    "openNotificationAccessSettings" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(null)
                    }
                    "hasNotificationAccess" -> result.success(hasNotificationAccess())
                    "readNotificationMetadata" -> {
                        if (!preferences.getBoolean("notificationMetadata", false)) {
                            result.error("CONSENT_REQUIRED", "Notification metadata consent is disabled.", null)
                        } else if (!hasNotificationAccess()) {
                            result.error("NOTIFICATION_ACCESS_REQUIRED", "Enable Notification Access in Android settings.", null)
                        } else {
                            val stored = PrivacyVault.decrypt(preferences.getString("notificationMetadataEvents", null))
                            result.success(stored)
                        }
                    }
                    "clearNotificationMetadata" -> {
                        preferences.edit().putString("notificationMetadataEvents", PrivacyVault.encrypt("[]")).apply()
                        result.success(null)
                    }
                    "clearConsent" -> {
                        incomingSharedText = null
                        preferences.edit()
                            .remove("deviceInfo").remove("batteryStatus")
                            .remove("selectedContacts").remove("sharedMessages").remove("notificationMetadata")
                            .putString("notificationMetadataEvents", PrivacyVault.encrypt("[]"))
                            .putString("selectedContactsList", PrivacyVault.encrypt("[]"))
                            .putString("sharedMessagesList", PrivacyVault.encrypt("[]"))
                            .apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun captureSharedText(source: Intent?) {
        if (source?.action == Intent.ACTION_SEND && source.type == "text/plain") {
            incomingSharedText = source.getStringExtra(Intent.EXTRA_TEXT)?.take(20000)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureSharedText(intent)
    }

    private fun hasNotificationAccess(): Boolean {
        val enabled = Settings.Secure.getString(contentResolver, "enabled_notification_listeners") ?: return false
        val listenerComponent = ComponentName(this, AppNotificationMetadataListener::class.java).flattenToString()
        return enabled.split(":").any { it.equals(listenerComponent, ignoreCase = true) }
    }

    @Deprecated("Deprecated by Android; retained for compatibility with the platform contact picker.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != contactPickerRequest) return
        val callback = pendingContactResult ?: return
        pendingContactResult = null
        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            callback.success(null)
            return
        }
        val uri: Uri = data.data!!
        var cursor: Cursor? = null
        try {
            cursor = contentResolver.query(
                uri,
                arrayOf(ContactsContract.Contacts.DISPLAY_NAME, ContactsContract.CommonDataKinds.Phone.NUMBER),
                null, null, null
            )
            if (cursor != null && cursor.moveToFirst()) {
                val name = cursor.getString(0) ?: ""
                val number = cursor.getString(1) ?: ""
                val prefs = getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
                if (!prefs.getBoolean("selectedContacts", false)) {
                    callback.error("CONSENT_REQUIRED", "Contact consent was revoked.", null)
                    return
                }
                val contacts = JSONArray(PrivacyVault.decrypt(prefs.getString("selectedContactsList", null)))
                val entry = JSONObject().put("name", name).put("number", number)
                val exists = (0 until contacts.length()).any {
                    contacts.optJSONObject(it)?.optString("number") == number
                }
                if (!exists) contacts.put(entry)
                prefs.edit().putString("selectedContactsList", PrivacyVault.encrypt(contacts.toString())).apply()
                callback.success(mapOf("name" to name, "number" to number))
            } else callback.success(null)
        } catch (error: Exception) {
            callback.error("CONTACT_READ_FAILED", error.message, null)
        } finally {
            cursor?.close()
        }
    }
}
