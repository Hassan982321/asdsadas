package com.ioslauncher.ios_launcher_pro

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/**
 * Bound by Android only after the user explicitly enables notification access.
 * This starter listener does not read, store, or forward notification contents yet.
 */
class LauncherNotificationListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        // Reserved for the opt-in custom notification center implementation.
    }
}
