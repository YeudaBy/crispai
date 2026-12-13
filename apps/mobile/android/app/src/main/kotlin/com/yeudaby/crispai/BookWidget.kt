package com.yeudaby.crispai

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapShader
import android.graphics.Canvas
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import java.io.File
import java.util.TimeZone
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * The "from my book" widget: one recipe from the book on this phone, a different one each day,
 * with its photo when it has one kept on the phone. "Another recipe" moves to the next one.
 */
class BookWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { render(context, manager, it) }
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
        if (intent.action == ACTION_NEXT) {
            val store = HomeStore(context)
            store.bookShift = store.bookShift + 1
            refresh(context)
            return
        }
        super.onReceive(context, intent)
    }

    companion object {
        private const val ACTION_NEXT = "com.yeudaby.crispai.widget.BOOK_NEXT"

        /** The longest side of the photo handed to the launcher (RemoteViews have a size cap). */
        private const val PHOTO_MAX_PX = 720
        private const val DAY_MILLIS = 24 * 60 * 60 * 1000L

        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, BookWidget::class.java))
            ids.forEach { render(context, manager, it) }
        }

        private fun render(context: Context, manager: AppWidgetManager, id: Int) {
            val store = HomeStore(context)
            val book = store.book
            val views = RemoteViews(context.packageName, R.layout.widget_book)
            if (book.isEmpty()) {
                showPlaceholder(context, views)
                views.setTextViewText(R.id.book_title, context.getString(R.string.widget_book_empty_title))
                views.setTextViewText(R.id.book_meta, context.getString(R.string.widget_book_empty_body))
                views.setViewVisibility(R.id.book_next, View.GONE)
                views.setOnClickPendingIntent(android.R.id.background, open(context, "/saved?view=book"))
                manager.updateAppWidget(id, views)
                return
            }
            val now = System.currentTimeMillis()
            val today = (now + TimeZone.getDefault().getOffset(now)) / DAY_MILLIS
            val index = Math.floorMod(today + store.bookShift, book.size.toLong()).toInt()
            val pick = book[index]
            views.setTextViewText(R.id.book_title, pick.title)
            val time = pick.minutes?.let { duration(context, it) }
            views.setTextViewText(R.id.book_meta, time ?: "")
            views.setViewVisibility(R.id.book_meta, if (time == null) View.GONE else View.VISIBLE)

            val photo = pick.photoPath?.let { loadPhoto(context, manager, id, it) }
            if (photo != null) {
                views.setImageViewBitmap(R.id.book_photo, photo)
                views.setViewVisibility(R.id.book_photo, View.VISIBLE)
                views.setViewVisibility(R.id.book_scrim, View.VISIBLE)
                views.setViewVisibility(R.id.book_placeholder, View.GONE)
                val onPhoto = context.getColor(R.color.widget_on_photo)
                views.setTextColor(R.id.book_title, onPhoto)
                views.setTextColor(R.id.book_meta, context.getColor(R.color.widget_on_photo_soft))
                views.setTextColor(R.id.book_eyebrow, onPhoto)
                views.setInt(R.id.book_next_icon, "setColorFilter", onPhoto)
            } else {
                showPlaceholder(context, views)
            }
            views.setViewVisibility(R.id.book_next, if (book.size > 1) View.VISIBLE else View.GONE)
            views.setOnClickPendingIntent(R.id.book_next, next(context))
            views.setOnClickPendingIntent(android.R.id.background, open(context, "/r/${pick.id}"))
            manager.updateAppWidget(id, views)
        }

        private fun showPlaceholder(context: Context, views: RemoteViews) {
            views.setViewVisibility(R.id.book_photo, View.GONE)
            views.setViewVisibility(R.id.book_scrim, View.GONE)
            views.setViewVisibility(R.id.book_placeholder, View.VISIBLE)
            views.setInt(android.R.id.background, "setBackgroundResource", R.drawable.widget_placeholder_background)
            views.setTextColor(R.id.book_title, context.getColor(R.color.widget_ink))
            views.setTextColor(R.id.book_meta, context.getColor(R.color.widget_ink_muted))
            views.setTextColor(R.id.book_eyebrow, context.getColor(R.color.widget_accent))
            views.setInt(R.id.book_next_icon, "setColorFilter", context.getColor(R.color.widget_accent))
        }

        /** "25 דק׳", "2 ש׳", "1:30 ש׳": the same short form as the app's time chips. */
        private fun duration(context: Context, minutes: Int): String? {
            if (minutes <= 0) return null
            if (minutes < 60) return context.getString(R.string.widget_minutes, minutes)
            val h = minutes / 60
            val m = minutes % 60
            return if (m == 0) {
                context.getString(R.string.widget_hours, h)
            } else {
                context.getString(R.string.widget_hours_minutes, h, m)
            }
        }

        /**
         * The photo cropped to the widget's shape with the launcher's corner radius, so the
         * corners are round on every Android version. Null when the file is gone or unreadable.
         */
        private fun loadPhoto(context: Context, manager: AppWidgetManager, id: Int, path: String): Bitmap? {
            val file = File(path)
            // Only the app's own files: the path came from the app, but check anyway.
            val appDir = File(context.applicationInfo.dataDir).canonicalPath + File.separator
            if (!file.canonicalPath.startsWith(appDir)) return null
            if (!file.isFile) return null
            val options = manager.getAppWidgetOptions(id)
            val metrics = context.resources.displayMetrics
            val widthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH).takeIf { it > 0 } ?: 180
            val heightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT).takeIf { it > 0 } ?: 180
            val scale = PHOTO_MAX_PX / max(widthDp, heightDp).toFloat() / metrics.density
            val outW = (widthDp * metrics.density * scale.coerceAtMost(1f)).roundToInt().coerceAtLeast(1)
            val outH = (heightDp * metrics.density * scale.coerceAtMost(1f)).roundToInt().coerceAtLeast(1)
            val source = decodeSampled(file, outW, outH) ?: return null
            val radius =
                context.resources.getDimension(R.dimen.widget_radius) * scale.coerceAtMost(1f)
            val out = Bitmap.createBitmap(outW, outH, Bitmap.Config.ARGB_8888)
            val shader = BitmapShader(source, Shader.TileMode.CLAMP, Shader.TileMode.CLAMP)
            val fill = max(outW / source.width.toFloat(), outH / source.height.toFloat())
            shader.setLocalMatrix(
                Matrix().apply {
                    setScale(fill, fill)
                    postTranslate((outW - source.width * fill) / 2f, (outH - source.height * fill) / 2f)
                }
            )
            val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG).apply { this.shader = shader }
            Canvas(out).drawRoundRect(RectF(0f, 0f, outW.toFloat(), outH.toFloat()), radius, radius, paint)
            source.recycle()
            return out
        }

        private fun decodeSampled(file: File, width: Int, height: Int): Bitmap? {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(file.path, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
            var sample = 1
            while (bounds.outWidth / (sample * 2) >= width && bounds.outHeight / (sample * 2) >= height) {
                sample *= 2
            }
            return BitmapFactory.decodeFile(file.path, BitmapFactory.Options().apply { inSampleSize = sample })
        }

        private fun open(context: Context, route: String): PendingIntent =
            PendingIntent.getActivity(
                context,
                2000,
                DeepLinks.intent(context, route),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

        private fun next(context: Context): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                2001,
                Intent(context, BookWidget::class.java).setAction(ACTION_NEXT),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
    }
}
