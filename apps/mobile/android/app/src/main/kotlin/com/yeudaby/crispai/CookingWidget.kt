package com.yeudaby.crispai

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews

/**
 * The "cooking now" widget: the recipe open in chef mode, the step the cook is on and up to two
 * timers. Running timers count down on their own (a Chronometer), so the widget needs no
 * updates while a timer runs; an alarm refreshes it when one ends.
 */
class CookingWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { render(context, manager, it) }
        scheduleNextChange(context, HomeStore(context).cooking)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) {
        render(context, manager, id)
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_REFRESH) {
            refresh(context)
            return
        }
        super.onReceive(context, intent)
    }

    companion object {
        private const val ACTION_REFRESH = "com.yeudaby.crispai.widget.COOKING_REFRESH"

        /** A recipe left open longer than this, with no timer running, no longer counts as cooking. */
        private const val STALE_MILLIS = 12 * 60 * 60 * 1000L

        /** How long a finished timer says "time's up" before it leaves the widget. */
        private const val DONE_SHOWN_MILLIS = 10 * 60 * 1000L

        /** Below this height (dp) the step text is left out, so the timer keeps its room. */
        private const val ROOMY_HEIGHT_DP = 150

        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, CookingWidget::class.java))
            ids.forEach { render(context, manager, it) }
            scheduleNextChange(context, HomeStore(context).cooking)
        }

        private fun render(context: Context, manager: AppWidgetManager, id: Int) {
            val views = RemoteViews(context.packageName, R.layout.widget_cooking)
            val now = System.currentTimeMillis()
            val cooking = HomeStore(context).cooking?.takeIf { stillCooking(it, now) }
            if (cooking == null) {
                views.setViewVisibility(R.id.cooking_content, View.GONE)
                views.setViewVisibility(R.id.cooking_empty, View.VISIBLE)
                views.setOnClickPendingIntent(android.R.id.background, open(context, "/search", 0))
                manager.updateAppWidget(id, views)
                return
            }
            views.setViewVisibility(R.id.cooking_content, View.VISIBLE)
            views.setViewVisibility(R.id.cooking_empty, View.GONE)
            views.setTextViewText(R.id.cooking_title, cooking.title)
            views.setTextViewText(
                R.id.cooking_step_count,
                context.getString(R.string.widget_cooking_step, cooking.stepNumber, cooking.stepCount),
            )
            views.setProgressBar(
                R.id.cooking_progress,
                cooking.stepCount.coerceAtLeast(1),
                cooking.stepNumber.coerceIn(0, cooking.stepCount),
                false,
            )
            views.setTextViewText(R.id.cooking_step, cooking.stepText)
            val height = manager.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            val roomy = height == 0 || height >= ROOMY_HEIGHT_DP
            views.setViewVisibility(R.id.cooking_step, if (roomy) View.VISIBLE else View.GONE)

            val shown = cooking.timers.filter { visible(it, now) }.take(if (roomy) 2 else 1)
            bindTimer(context, views, shown.getOrNull(0), now, R.id.timer1, R.id.timer1_label, R.id.timer1_clock, R.id.timer1_done)
            bindTimer(context, views, shown.getOrNull(1), now, R.id.timer2, R.id.timer2_label, R.id.timer2_clock, R.id.timer2_done)

            views.setOnClickPendingIntent(
                android.R.id.background,
                open(context, "/r/${cooking.recipeId}/cook", 1),
            )
            manager.updateAppWidget(id, views)
        }

        private fun bindTimer(
            context: Context,
            views: RemoteViews,
            timer: TimerState?,
            now: Long,
            row: Int,
            label: Int,
            clock: Int,
            done: Int,
        ) {
            if (timer == null) {
                views.setViewVisibility(row, View.GONE)
                return
            }
            views.setViewVisibility(row, View.VISIBLE)
            val ends = timer.endsAtMillis
            if (ends != null && ends <= now) {
                views.setTextViewText(label, timer.label)
                views.setViewVisibility(clock, View.GONE)
                views.setViewVisibility(done, View.VISIBLE)
                return
            }
            views.setViewVisibility(clock, View.VISIBLE)
            views.setViewVisibility(done, View.GONE)
            val left = if (ends != null) ends - now else timer.remainingSeconds * 1000
            // A Chronometer counts from `base` on the elapsed-time clock: for a countdown, that
            // is the moment the timer reaches zero.
            views.setChronometer(clock, SystemClock.elapsedRealtime() + left, null, ends != null)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                views.setChronometerCountDown(clock, true)
            }
            views.setTextViewText(
                label,
                if (ends == null) context.getString(R.string.widget_timer_paused, timer.label) else timer.label,
            )
        }

        private fun visible(timer: TimerState, now: Long): Boolean {
            val ends = timer.endsAtMillis ?: return timer.remainingSeconds > 0
            return now < ends + DONE_SHOWN_MILLIS
        }

        private fun stillCooking(cooking: CookingState, now: Long): Boolean =
            now - cooking.updatedAtMillis < STALE_MILLIS ||
                cooking.timers.any { (it.endsAtMillis ?: 0) > now }

        /**
         * Wakes the widget when a timer ends (to say "time's up") and when that note should go.
         * Inexact on purpose: the phone's Clock app does the ringing, so a minute late is fine.
         */
        private fun scheduleNextChange(context: Context, cooking: CookingState?) {
            val alarms = context.getSystemService(AlarmManager::class.java) ?: return
            val intent =
                PendingIntent.getBroadcast(
                    context,
                    0,
                    Intent(context, CookingWidget::class.java).setAction(ACTION_REFRESH),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
            val now = System.currentTimeMillis()
            val next =
                cooking
                    ?.timers
                    ?.mapNotNull { it.endsAtMillis }
                    ?.flatMap { listOf(it, it + DONE_SHOWN_MILLIS) }
                    ?.filter { it > now }
                    ?.minOrNull()
            if (next == null) {
                alarms.cancel(intent)
            } else {
                alarms.set(AlarmManager.RTC, next, intent)
            }
        }

        private fun open(context: Context, route: String, requestCode: Int): PendingIntent =
            PendingIntent.getActivity(
                context,
                REQUEST_BASE + requestCode,
                DeepLinks.intent(context, route),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

        private const val REQUEST_BASE = 1000
    }
}
