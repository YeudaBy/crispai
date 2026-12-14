package com.yeudaby.crispai

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.AlarmClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Cooking timers are also handed to Android's own Clock app, so they ring with the phone's
 * alarm sound even when CrispAI is closed or the screen is locked. The links channel opens
 * https pages (the website's terms, a profile's own links) in the phone's browser, and hands a
 * link to Android's share sheet.
 *
 * Google Play in-app updates live in [InAppUpdates]; home-screen widgets and the launcher's
 * "continue cooking" shortcut in [HomeSurfaces]. Shortcuts and widgets open screens through
 * `crispai://open/` links, and links to the website open here as App Links; [DeepLinks] checks
 * both before Flutter routes them. Text and photos
 * shared into the app from other apps arrive through [ShareInbox].
 */
class MainActivity : FlutterActivity() {
    private var updates: InAppUpdates? = null
    private var home: HomeSurfaces? = null
    private var shares: ShareInbox? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        DeepLinks.clean(this, intent)
        super.onCreate(savedInstanceState)
        shares?.accept(intent)
    }

    override fun onNewIntent(intent: Intent) {
        DeepLinks.clean(this, intent)
        super.onNewIntent(intent)
        shares?.accept(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        updates = InAppUpdates(this, flutterEngine.dartExecutor.binaryMessenger)
        home = HomeSurfaces(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        shares = ShareInbox(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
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
                    "share" -> result.success(share(call.argument<String>("text") ?: ""))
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

    /** Opens Android's share sheet with [text]. True when the sheet opened. */
    private fun share(text: String): Boolean {
        if (text.isBlank()) return false
        val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
        return try {
            startActivity(Intent.createChooser(send, null))
            true
        } catch (e: ActivityNotFoundException) {
            false
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        updates?.dispose()
        updates = null
        home?.dispose()
        home = null
        shares?.dispose()
        shares = null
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
