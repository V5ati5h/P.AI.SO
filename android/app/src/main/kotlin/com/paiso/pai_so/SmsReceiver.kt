package com.paiso.pai_so

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Telephony
import android.util.Log

class SmsReceiver : BroadcastReceiver() {
    companion object {
        const val TAG = "SmsReceiver"
        const val PREF_NAME = "paiso_sms"
        const val PENDING_SMS_KEY = "pending_sms"
        const val MAX_PENDING = 50

        fun getPendingSms(context: Context): List<String> {
            val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            return prefs.getStringSet(PENDING_SMS_KEY, emptySet())?.toList() ?: emptyList()
        }

        fun clearPendingSms(context: Context) {
            context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE).edit()
                .remove(PENDING_SMS_KEY)
                .apply()
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return

        val messages = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT) {
            Telephony.Sms.Intents.getMessagesFromIntent(intent)
        } else {
            @Suppress("DEPRECATION")
            intent.extras?.get("pdus")?.let { pdus ->
                (pdus as Array<*>).mapNotNull { pdu ->
                    android.telephony.SmsMessage.createFromPdu(pdu as ByteArray)
                }
            }?.toTypedArray()
        } ?: return

        for (msg in messages) {
            val body = msg.messageBody ?: continue
            val sender = msg.originatingAddress ?: "Unknown"
            val smsData = "$sender||$body"

            Log.d(TAG, "SMS received from: $sender")

            val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
            val pending = prefs.getStringSet(PENDING_SMS_KEY, mutableSetOf())?.toMutableSet() ?: mutableSetOf()
            pending.add(smsData)
            if (pending.size > MAX_PENDING) {
                val excess = pending.size - MAX_PENDING
                pending.toList().take(excess).forEach { pending.remove(it) }
            }
            prefs.edit().putStringSet(PENDING_SMS_KEY, pending).apply()
        }
    }
}
