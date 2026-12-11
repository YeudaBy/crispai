package com.yeudaby.crispai

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.AlarmClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Cooking timers are also handed to Android's own Clock app, so they ring with the phone's
 * alarm sound even when CrispAI is closed or the screen is locked. The links channel opens the
 * website's terms and privacy pages in the phone's browser.
 *
 * Google Play in-app updates live in [InAppUpdates].
 */
class MainActivity : FlutterActivity() {
    private var updates: InAppUpdates? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        updates = InAppUpdates(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.crispai/clock")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setTimer" -> {
                        val seconds = call.argument<Int>("seconds") ?: 0
                        val label = call.argument<String>("label") ?: ""
                        result.success(setTimer(seconds, label))
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.crispai/links")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "open" -> result.success(openUrl(call.argument<String>("url") ?: ""))
                    else -> result.notImplemented()
                }
            }
    }

    /** True when a browser took the page. Only https addresses are opened. */
    private fun openUrl(url: String): Boolean {
        val uri = Uri.parse(url)
        if (uri.scheme != "https" || uri.host.isNullOrEmpty()) return false
        return try {
            startActivity(Intent(Intent.ACTION_VIEW, uri).addCategory(Intent.CATEGORY_BROWSABLE))
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        updates?.dispose()
        updates = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** True when the Clock app accepted the timer. Never leaves CrispAI (EXTRA_SKIP_UI). */
    private fun setTimer(seconds: Int, label: String): Boolean {
        if (seconds !in 1..86_400) return false
        val intent = Intent(AlarmClock.ACTION_SET_TIMER).apply {
            putExtra(AlarmClock.EXTRA_LENGTH, seconds)
            putExtra(AlarmClock.EXTRA_MESSAGE, label.take(60))
            putExtra(AlarmClock.EXTRA_SKIP_UI, true)
        }
        return try {
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            false
        } catch (e: SecurityException) {
            false
        }
    }
}
