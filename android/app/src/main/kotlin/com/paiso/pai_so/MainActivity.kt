package com.paiso.pai_so

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.paiso.pai_so/sms"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getPendingSms" -> {
                    val smsList = SmsReceiver.getPendingSms(this)
                    SmsReceiver.clearPendingSms(this)
                    result.success(smsList)
                }
                "clearPendingSms" -> {
                    SmsReceiver.clearPendingSms(this)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
