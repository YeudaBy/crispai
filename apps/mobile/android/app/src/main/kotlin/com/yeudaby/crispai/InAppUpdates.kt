package com.yeudaby.crispai

import android.app.Activity
import android.content.Context
import com.google.android.play.core.appupdate.AppUpdateInfo
import com.google.android.play.core.appupdate.AppUpdateManager
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.InstallStateUpdatedListener
import com.google.android.play.core.install.model.ActivityResult
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Google Play In-App Updates, exposed to Dart.
 *
 * - `app.crispai/updates` (methods): `check`, `start` {type: flexible|immediate}, `complete`.
 * - `app.crispai/updates/state` (events): install progress of a flexible update.
 *
 * Dart decides which flow to start (lib/features/updates/update_policy.dart). This class only
 * talks to Play. It works only when the app was installed from Google Play (a test track or
 * internal app sharing); anywhere else `check` returns null.
 */
class InAppUpdates(private val activity: Activity, messenger: BinaryMessenger) {
    private val manager: AppUpdateManager =
        AppUpdateManagerFactory.create(activity.applicationContext)
    private val prefs = activity.getSharedPreferences("crispai_updates", Context.MODE_PRIVATE)
    private val methods = MethodChannel(messenger, "app.crispai/updates")
    private val states = EventChannel(messenger, "app.crispai/updates/state")
    private var sink: EventChannel.EventSink? = null
    private val listener = InstallStateUpdatedListener { state ->
        sink?.success(
            mapOf(
                "installStatus" to installStatusName(state.installStatus()),
                "bytesDownloaded" to state.bytesDownloaded(),
                "totalBytes" to state.totalBytesToDownload(),
            )
        )
    }

    init {
        methods.setMethodCallHandler { call, result ->
            when (call.method) {
                "check" -> check(result)
                "start" -> start(call.argument<String>("type"), result)
                "complete" -> {
                    manager.completeUpdate()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        states.setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    sink = events
                    manager.registerListener(listener)
                }

                override fun onCancel(arguments: Any?) {
                    manager.unregisterListener(listener)
                    sink = null
                }
            }
        )
    }

    fun dispose() {
        manager.unregisterListener(listener)
        sink = null
        methods.setMethodCallHandler(null)
        states.setStreamHandler(null)
    }

    private fun check(result: MethodChannel.Result) {
        manager.appUpdateInfo
            .addOnSuccessListener { info -> result.success(describe(info)) }
            // Not installed from Play, no Play Store, or offline: behave as if there is no update.
            .addOnFailureListener { result.success(null) }
    }

    private fun start(type: String?, result: MethodChannel.Result) {
        val updateType =
            when (type) {
                "immediate" -> AppUpdateType.IMMEDIATE
                "flexible" -> AppUpdateType.FLEXIBLE
                else -> {
                    result.error("bad_type", "type must be flexible or immediate", null)
                    return
                }
            }
        val options = AppUpdateOptions.newBuilder(updateType).build()
        // Each AppUpdateInfo can start one flow only, so ask Play for a fresh one.
        manager.appUpdateInfo
            .addOnSuccessListener { info ->
                if (!info.isUpdateTypeAllowed(options)) {
                    result.success("failed")
                    return@addOnSuccessListener
                }
                manager
                    .startUpdateFlow(info, activity, options)
                    .addOnSuccessListener { code ->
                        when (code) {
                            Activity.RESULT_OK -> result.success("accepted")
                            Activity.RESULT_CANCELED -> {
                                rememberDeclined(info.availableVersionCode())
                                result.success("declined")
                            }
                            ActivityResult.RESULT_IN_APP_UPDATE_FAILED -> result.success("failed")
                            else -> result.success("failed")
                        }
                    }
                    .addOnFailureListener { result.success("failed") }
            }
            .addOnFailureListener { result.success("failed") }
    }

    /** Remembers when the person said "not now" to this version, so we don't ask on every launch. */
    private fun rememberDeclined(versionCode: Int) {
        prefs.edit()
            .putInt(KEY_DECLINED_VERSION, versionCode)
            .putLong(KEY_DECLINED_AT, System.currentTimeMillis())
            .apply()
    }

    private fun describe(info: AppUpdateInfo): Map<String, Any?> {
        val declinedAt =
            if (prefs.getInt(KEY_DECLINED_VERSION, -1) == info.availableVersionCode()) {
                prefs.getLong(KEY_DECLINED_AT, 0L).takeIf { it > 0L }
            } else {
                null
            }
        return mapOf(
            "availability" to availabilityName(info.updateAvailability()),
            "installStatus" to installStatusName(info.installStatus()),
            "availableVersionCode" to info.availableVersionCode(),
            "priority" to info.updatePriority(),
            "stalenessDays" to info.clientVersionStalenessDays(),
            "flexibleAllowed" to info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE),
            "immediateAllowed" to info.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE),
            "bytesDownloaded" to info.bytesDownloaded(),
            "totalBytes" to info.totalBytesToDownload(),
            "declinedAtMillis" to declinedAt,
        )
    }

    private fun availabilityName(value: Int): String =
        when (value) {
            UpdateAvailability.UPDATE_AVAILABLE -> "available"
            UpdateAvailability.UPDATE_NOT_AVAILABLE -> "notAvailable"
            UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS -> "inProgress"
            else -> "unknown"
        }

    private fun installStatusName(value: Int): String =
        when (value) {
            InstallStatus.PENDING -> "pending"
            InstallStatus.DOWNLOADING -> "downloading"
            InstallStatus.DOWNLOADED -> "downloaded"
            InstallStatus.INSTALLING -> "installing"
            InstallStatus.INSTALLED -> "installed"
            InstallStatus.FAILED -> "failed"
            InstallStatus.CANCELED -> "canceled"
            else -> "unknown"
        }

    private companion object {
        const val KEY_DECLINED_VERSION = "declined_version"
        const val KEY_DECLINED_AT = "declined_at"
    }
}
