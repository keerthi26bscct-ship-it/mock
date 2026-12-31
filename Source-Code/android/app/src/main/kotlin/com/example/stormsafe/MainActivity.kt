package com.example.stormsafe

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val locationChannelName = "com.example.stormsafe/location"
    private val notificationChannelName = "com.example.stormsafe/notifications"
    private val reminderChannelId = "stormsafe_reminders"

    private val locationRequestCode = 4091
    private val notificationRequestCode = 4092

    private var pendingLocationResult: MethodChannel.Result? = null
    private var pendingNotificationPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ensureNotificationChannel()

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, locationChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getCurrentLocation" -> handleGetCurrentLocation(result)
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, notificationChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestPermission" -> handleRequestNotificationPermission(result)
                    "showNotification" -> handleShowNotification(call, result)
                    "cancelAll" -> handleCancelAllNotifications(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleGetCurrentLocation(result: MethodChannel.Result) {
        if (hasLocationPermission()) {
            deliverLastKnownLocation(result)
            return
        }

        if (pendingLocationResult != null) {
            result.error("REQUEST_IN_PROGRESS", "A location permission request is already active.", null)
            return
        }

        pendingLocationResult = result
        requestPermissions(
            arrayOf(
                Manifest.permission.ACCESS_COARSE_LOCATION,
                Manifest.permission.ACCESS_FINE_LOCATION,
            ),
            locationRequestCode,
        )
    }

    private fun handleRequestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }

        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
            return
        }

        if (pendingNotificationPermissionResult != null) {
            result.error("REQUEST_IN_PROGRESS", "Notification permission request is already active.", null)
            return
        }

        pendingNotificationPermissionResult = result
        requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            notificationRequestCode,
        )
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val channel = NotificationChannel(
            reminderChannelId,
            "StormSafe Reminders",
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = "Thunderstorm safety reminders and preparedness checklist reminders."
        }
        manager.createNotificationChannel(channel)
    }

    private fun handleShowNotification(
        call: io.flutter.plugin.common.MethodCall,
        result: MethodChannel.Result,
    ) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            result.error("PERMISSION_DENIED", "Notification permission was not granted.", null)
            return
        }

        val id = call.argument<Int>("id") ?: 1001
        val title = call.argument<String>("title") ?: "StormSafe Reminder"
        val body = call.argument<String>("body") ?: "Stay alert and review your storm safety steps."

        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        if (manager == null) {
            result.error("SERVICE_UNAVAILABLE", "Notification service is unavailable.", null)
            return
        }

        ensureNotificationChannel()

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, reminderChannelId)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        val iconRes = if (applicationInfo.icon != 0) applicationInfo.icon else android.R.drawable.ic_dialog_info
        val notification = builder
            .setSmallIcon(iconRes)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .build()

        manager.notify(id, notification)
        result.success(true)
    }

    private fun handleCancelAllNotifications(result: MethodChannel.Result) {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        manager?.cancelAll()
        result.success(true)
    }

    private fun hasLocationPermission(): Boolean {
        val coarse = checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
        val fine = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
        return coarse || fine
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        when (requestCode) {
            locationRequestCode -> {
                val pending = pendingLocationResult ?: return
                pendingLocationResult = null
                val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED }
                if (!granted) {
                    pending.error("PERMISSION_DENIED", "Location permission was denied.", null)
                    return
                }
                deliverLastKnownLocation(pending)
            }

            notificationRequestCode -> {
                val pending = pendingNotificationPermissionResult ?: return
                pendingNotificationPermissionResult = null
                val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED }
                pending.success(granted)
            }
        }
    }

    private fun deliverLastKnownLocation(result: MethodChannel.Result) {
        val manager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (manager == null) {
            result.error("SERVICE_UNAVAILABLE", "Location service is unavailable.", null)
            return
        }

        try {
            val providers = listOf(
                LocationManager.GPS_PROVIDER,
                LocationManager.NETWORK_PROVIDER,
                LocationManager.PASSIVE_PROVIDER,
            )

            var bestLocation: Location? = null
            for (provider in providers) {
                if (!manager.isProviderEnabled(provider) && provider != LocationManager.PASSIVE_PROVIDER) {
                    continue
                }
                val candidate = manager.getLastKnownLocation(provider) ?: continue
                if (bestLocation == null || candidate.time > bestLocation.time) {
                    bestLocation = candidate
                }
            }

            if (bestLocation == null) {
                result.error(
                    "LOCATION_UNAVAILABLE",
                    "Could not read your device location. Please select a city manually.",
                    null,
                )
                return
            }

            result.success(
                mapOf(
                    "latitude" to bestLocation.latitude,
                    "longitude" to bestLocation.longitude,
                ),
            )
        } catch (_: SecurityException) {
            result.error("PERMISSION_DENIED", "Location permission is required.", null)
        }
    }
}
