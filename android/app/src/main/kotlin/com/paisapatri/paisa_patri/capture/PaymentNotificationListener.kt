package com.paisapatri.paisa_patri.capture

import android.app.Notification
import android.content.ComponentName
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/**
 * Passes money notifications from payment and SMS apps to Dart, which saves
 * them. Every other notification is ignored. Android keeps this running when
 * the app is closed.
 */
class PaymentNotificationListener : NotificationListenerService() {
    companion object {
        private val paymentApps = setOf(
            "com.f1soft.esewa",
            "com.khalti",
            "com.f1soft.nabilmbank",
        )

        // Bank SMS arrive as notifications of the messaging app.
        private val smsApps = setOf(
            "com.google.android.apps.messaging",
            "com.samsung.android.messaging",
        )

        private val money = Regex("""\b(NPR|Rs|INR)\.?\s*\d""", RegexOption.IGNORE_CASE)

        /** Set while the app's screen is listening, to refresh its lists. */
        var onSaved: (() -> Unit)? = null
    }

    private var engine: CaptureEngine? = null

    /** Catches up on payments still in the panel. Repeats are not saved twice. */
    override fun onListenerConnected() {
        activeNotifications?.forEach(::onNotificationPosted)
    }

    override fun onListenerDisconnected() {
        // Asks Android to connect again. Does nothing if access was turned off.
        requestRebind(ComponentName(this, PaymentNotificationListener::class.java))
    }

    override fun onDestroy() {
        engine?.destroy()
        engine = null
        super.onDestroy()
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val app = sbn.packageName
        if (app !in paymentApps && app !in smsApps) return
        // A summary only repeats the notifications grouped under it.
        if (sbn.notification.flags and Notification.FLAG_GROUP_SUMMARY != 0) return

        val extras = sbn.notification.extras
        val text = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?: extras.getCharSequence(Notification.EXTRA_TEXT))?.toString() ?: return
        // Personal messages and OTPs without an amount stop here.
        if (!money.containsMatchIn(text)) return

        val running = engine ?: CaptureEngine(this) { onSaved?.invoke() }.also { engine = it }
        running.send(
            mapOf(
                "app" to app,
                // For an SMS the title is the sender.
                "title" to (extras.getCharSequence(Notification.EXTRA_TITLE)?.toString() ?: ""),
                "text" to text,
                "postTime" to sbn.postTime,
                "isSms" to (app in smsApps),
            ),
        )
    }
}
