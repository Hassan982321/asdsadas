package com.ioslauncher.ios_launcher_pro

import android.app.role.RoleManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val channel = "ios_launcher/native"
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            try {
                when(call.method) {
                    "getApps" -> {
                        val intent = Intent(Intent.ACTION_MAIN, null).addCategory(Intent.CATEGORY_LAUNCHER)
                        val apps = packageManager.queryIntentActivities(intent, PackageManager.MATCH_ALL)
                            .mapNotNull { ri ->
                                val pkg = ri.activityInfo?.packageName ?: return@mapNotNull null
                                mapOf("name" to ri.loadLabel(packageManager).toString(), "packageName" to pkg)
                            }.distinctBy { it["packageName"] }.sortedBy { it["name"].toString().lowercase() }
                        result.success(apps)
                    }
                    "launchApp" -> {
                        val pkg = call.argument<String>("packageName")
                        val launch = pkg?.let { packageManager.getLaunchIntentForPackage(it) }
                        if (launch != null) { launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK); startActivity(launch); result.success(true) }
                        else result.success(false)
                    }
                    "openHomeSettings" -> { startActivity(Intent(Settings.ACTION_HOME_SETTINGS)); result.success(null) }
                    "requestDefaultHome" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                            val roleManager = getSystemService(RoleManager::class.java)
                            if (roleManager != null && roleManager.isRoleAvailable(RoleManager.ROLE_HOME) &&
                                !roleManager.isRoleHeld(RoleManager.ROLE_HOME)) {
                                startActivity(roleManager.createRequestRoleIntent(RoleManager.ROLE_HOME))
                            } else {
                                startActivity(Intent(Settings.ACTION_HOME_SETTINGS))
                            }
                        } else {
                            startActivity(Intent(Settings.ACTION_HOME_SETTINGS))
                        }
                        result.success(null)
                    }
                    "openNotificationAccess" -> { startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)); result.success(null) }
                    "openUsageAccess" -> { startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)); result.success(null) }
                    "openWifiSettings" -> { startActivity(Intent(Settings.Panel.ACTION_WIFI)); result.success(null) }
                    "openBluetoothSettings" -> { startActivity(Intent(Settings.ACTION_BLUETOOTH_SETTINGS)); result.success(null) }
                    "openSystemSettings" -> { startActivity(Intent(Settings.ACTION_SETTINGS)); result.success(null) }
                    "openRotationSettings" -> { startActivity(Intent(Settings.ACTION_DISPLAY_SETTINGS)); result.success(null) }
                    "openAppDetails" -> { startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))); result.success(null) }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) { result.error("ANDROID_ERROR", e.message, null) }
        }
    }
}
