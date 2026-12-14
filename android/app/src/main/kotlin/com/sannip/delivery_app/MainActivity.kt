package com.sannip.delivery_app

import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        /// Opens the phone's own settings page of one notification channel (where the delivery man switches the sound on).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "delivery/notification_settings").setMethodCallHandler { call, result ->
            if (call.method == "openChannel") {
                try {
                    val intent = Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                    intent.putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    intent.putExtra(Settings.EXTRA_CHANNEL_ID, call.argument<String>("channelId"))
                    startActivity(intent)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("failed", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
