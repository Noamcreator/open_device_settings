package me.noam.open_device_settings

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class OpenDeviceSettingsPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {

    private lateinit var channel: MethodChannel
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "open_device_settings")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityBinding = binding
    }

    override fun onDetachedFromActivity() {
        activityBinding = null
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        val activity = activityBinding?.activity
        if (activity == null) {
            result.error("NO_ACTIVITY", "Plugin requires a foreground activity", null)
            return
        }

        when (call.method) {
            "openSettings" -> {
                val panelName = call.argument<String>("panel") ?: run {
                    result.error("INVALID_ARGUMENT", "panel is required", null)
                    return
                }
                val packageName = call.argument<String>("packageName") ?: activity.packageName
                val intent = getIntentForPanel(panelName, packageName)
                result.success(launchIntent(activity, intent))
            }
            "isSupported" -> {
                val panelName = call.argument<String>("panel") ?: run {
                    result.error("INVALID_ARGUMENT", "panel is required", null)
                    return
                }
                result.success(isSupportedPanel(panelName))
            }
            "openSystemSettings" -> {
                val intent = Intent(Settings.ACTION_SETTINGS)
                result.success(launchIntent(activity, intent))
            }
            else -> result.notImplemented()
        }
    }

    private fun launchIntent(activity: android.app.Activity, intent: Intent?): Boolean {
        if (intent == null) return false
        return try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            activity.startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (e: Exception) {
            false
        }
    }

    private fun isSupportedPanel(panelName: String): Boolean {
        return when (panelName) {
            // Android-only
            "nfc" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.JELLY_BEAN
            "hotspot" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.N
            "dataUsage" -> true
            "developerOptions" -> true
            "usb" -> true
            "googleAccount" -> true
            "ignoreBatteryOptimization" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.M
            "writeSystemSettings" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.M
            "manageAllFiles" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.R
            "installUnknownApps" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
            "usageAccess" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1
            "notificationListenerSettings" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1
            "overlayPermission" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.M
            "appNotificationChannel" -> Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
            // iOS/macOS only — not on Android
            "appleAccount", "screenTime" -> false
            // Desktop only
            "multipleDisplays", "touchpad", "mouse", "keyboardShortcuts", "printer" -> false
            // Broadly supported on Android
            else -> true
        }
    }

    private fun getIntentForPanel(panelName: String, packageName: String): Intent? {
        return when (panelName) {
            // ─── Network ──────────────────────────────────────────────────────
            "wifi" -> Intent(Settings.ACTION_WIFI_SETTINGS)
            "ethernet" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // Correction : Remplacement de ACTION_ETHERNET_SETTINGS qui est caché
                Intent("android.settings.ETHERNET_SETTINGS")
            } else {
                Intent(Settings.ACTION_WIRELESS_SETTINGS)
            }
            "bluetooth" -> Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
            "nfc" -> Intent(Settings.ACTION_NFC_SETTINGS)
            "mobileData" -> Intent(Settings.ACTION_DATA_ROAMING_SETTINGS)
            "hotspot" -> Intent(Settings.ACTION_WIRELESS_SETTINGS)
            "vpn" -> Intent(Settings.ACTION_VPN_SETTINGS)
            "airplaneMode" -> Intent(Settings.ACTION_AIRPLANE_MODE_SETTINGS)
            "network" -> Intent(Settings.ACTION_WIRELESS_SETTINGS)
            "dataUsage" -> Intent(Settings.ACTION_DATA_ROAMING_SETTINGS)
            "dns" -> Intent(Settings.ACTION_WIRELESS_SETTINGS)

            // ─── Display ──────────────────────────────────────────────────────
            "display" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "brightness" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "nightMode" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent("android.settings.NIGHT_DISPLAY_SETTINGS")
            } else {
                Intent(Settings.ACTION_DISPLAY_SETTINGS)
            }
            "wallpaper" -> Intent(Intent.ACTION_SET_WALLPAPER)
            "screenResolution" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "screenTimeout" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "fontSize" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "textSize" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "darkMode" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "colorCorrection" -> Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)

            // ─── Sound ────────────────────────────────────────────────────────
            "sound" -> Intent(Settings.ACTION_SOUND_SETTINGS)
            "volume" -> Intent(Settings.ACTION_SOUND_SETTINGS)
            "notification" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                }
            } else {
                Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            }
            "doNotDisturb" -> Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            "ringtone" -> Intent(Settings.ACTION_SOUND_SETTINGS)
            "alarms" -> Intent(Settings.ACTION_SOUND_SETTINGS)
            "captionSettings" -> Intent(Settings.ACTION_CAPTIONING_SETTINGS)

            // ─── Apps ─────────────────────────────────────────────────────────
            "apps" -> Intent(Settings.ACTION_APPLICATION_SETTINGS)
            "storage" -> Intent(Settings.ACTION_INTERNAL_STORAGE_SETTINGS)
            "defaultApps" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                Intent(Settings.ACTION_MANAGE_DEFAULT_APPS_SETTINGS)
            } else {
                Intent(Settings.ACTION_APPLICATION_SETTINGS)
            }
            "appPermissions" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else {
                Intent(Settings.ACTION_APPLICATION_SETTINGS)
            }
            "appNotifications" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                }
            } else {
                Intent(Settings.ACTION_APPLICATION_SETTINGS)
            }
            "appNotificationChannel" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                }
            } else {
                null
            }

            // ─── Security & Privacy ───────────────────────────────────────────
            "security" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "privacy" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                Intent(Settings.ACTION_PRIVACY_SETTINGS)
            } else {
                Intent(Settings.ACTION_SECURITY_SETTINGS)
            }
            "location" -> Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS)
            "screenLock" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "fingerprint" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                Intent(Settings.ACTION_FINGERPRINT_ENROLL)
            } else {
                Intent(Settings.ACTION_SECURITY_SETTINGS)
            }
            "faceRecognition" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "twoFactorAuth" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "encryption" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "permissions" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else {
                Intent(Settings.ACTION_APPLICATION_SETTINGS)
            }
            "trustedCredentials" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "cameraMicrophone" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else {
                Intent(Settings.ACTION_APPLICATION_SETTINGS)
            }

            // ─── Battery ──────────────────────────────────────────────────────
            "battery" -> Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS)
            "powerSaver" -> Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS)
            "batteryUsage" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                Intent(Intent.ACTION_POWER_USAGE_SUMMARY)
            } else {
                Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS)
            }
            "sleep" -> Intent(Settings.ACTION_DISPLAY_SETTINGS)
            "powerManagement" -> Intent(Settings.ACTION_BATTERY_SAVER_SETTINGS)

            // ─── Accounts ─────────────────────────────────────────────────────
            "accounts" -> Intent(Settings.ACTION_SYNC_SETTINGS)
            "sync" -> Intent(Settings.ACTION_SYNC_SETTINGS)
            "cloudBackup" -> Intent(Settings.ACTION_SYNC_SETTINGS)
            "googleAccount" -> Intent(Settings.ACTION_SYNC_SETTINGS)

            // ─── System ───────────────────────────────────────────────────────
            "about" -> Intent(Settings.ACTION_DEVICE_INFO_SETTINGS)
            "system" -> Intent(Settings.ACTION_SETTINGS)
            "language" -> Intent(Settings.ACTION_LOCALE_SETTINGS)
            "keyboard" -> Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)
            "dateTime" -> Intent(Settings.ACTION_DATE_SETTINGS)
            "region" -> Intent(Settings.ACTION_LOCALE_SETTINGS)
            "accessibility" -> Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
            "developerOptions" -> Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS)
            "softwareUpdate" -> {
                // Correction : La constante système n'existe pas, on passe par la chaîne brute
                Intent("android.settings.SYSTEM_UPDATE_SETTINGS")
            }
            "reset" -> {
                // Correction : ACTION_FACTORY_TEST pose problème, on redirige vers les paramètres globaux de sauvegarde/reset
                Intent(Settings.ACTION_PRIVACY_SETTINGS)
            }
            "backup" -> Intent(Settings.ACTION_PRIVACY_SETTINGS)
            "search" -> Intent(Settings.ACTION_SETTINGS)

            // ─── Hardware ─────────────────────────────────────────────────────
            "camera" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else {
                Intent(Settings.ACTION_APPLICATION_SETTINGS)
            }
            "microphone" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else {
                Intent(Settings.ACTION_APPLICATION_SETTINGS)
            }
            "usb" -> {
                // Correction : Remplacement de ACTION_USB_SETTINGS qui est une constante cachée
                Intent("android.settings.USB_SETTINGS")
            }
            "bluetoothDevices" -> Intent(Settings.ACTION_BLUETOOTH_SETTINGS)

            // ─── Family ───────────────────────────────────────────────────────
            "parentalControls" -> Intent(Settings.ACTION_SETTINGS)

            // ─── Special Android Permissions ──────────────────────────────────
            "ignoreBatteryOptimization" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else { null }
            "writeSystemSettings" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_MANAGE_WRITE_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else { null }
            "manageAllFiles" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION)
            } else { null }
            "installUnknownApps" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else { null }
            "usageAccess" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1) {
                Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            } else { null }
            "notificationListenerSettings" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1) {
                Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            } else { null }
            "overlayPermission" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION).apply {
                    data = Uri.parse("package:$packageName")
                }
            } else { null }

            else -> null
        }
    }
}