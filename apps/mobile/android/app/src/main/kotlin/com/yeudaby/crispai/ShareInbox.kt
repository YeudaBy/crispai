package com.yeudaby.crispai

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/**
 * Receives text and photos from Android's share sheet ("Share → Crispai"). Flutter takes each
 * one over `app.crispai/share` and turns it into a new recipe in the book.
 *
 * Another app chooses what it sends, so a photo is only read from a `content://` address that
 * belongs to some other app: never a `file://` path and never one of Crispai's own providers,
 * either of which could point at Crispai's private files. Photos are decoded and saved again as
 * a JPEG of at most [MAX_SIDE] pixels, which drops their metadata (such as where they were
 * taken).
 */
class ShareInbox(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, CHANNEL)
    private val main = Handler(Looper.getMainLooper())
    private val pending = ArrayDeque<Map<String, Any?>>()

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "take" -> result.success(pending.removeFirstOrNull())
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Takes a share out of [intent], if it is one, and turns the intent into a plain launch so
     * that it isn't handled twice (the activity keeps its intent across restarts).
     */
    fun accept(intent: Intent?) {
        val item = read(intent) ?: return
        intent?.action = Intent.ACTION_MAIN
        intent?.replaceExtras(null as android.os.Bundle?)
        intent?.clipData = null
        val text = item.text
        val subject = item.subject
        val stream = item.stream
        if (stream == null) {
            deliver(mapOf("subject" to subject, "text" to text))
            return
        }
        worker.execute {
            val photo = loadPhoto(stream)
            main.post {
                if (photo != null || !text.isNullOrBlank() || !subject.isNullOrBlank()) {
                    deliver(mapOf("subject" to subject, "text" to text, "photo" to photo))
                }
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }

    private fun deliver(item: Map<String, Any?>) {
        pending.addLast(item)
        channel.invokeMethod("shared", null)
    }

    private class Shared(val subject: String?, val text: String?, val stream: Uri?)

    private fun read(intent: Intent?): Shared? {
        if (intent?.action != Intent.ACTION_SEND) return null
        val type = intent.type ?: return null
        val subject = intent.getStringExtra(Intent.EXTRA_SUBJECT)?.take(300)
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
        val stream = if (type.startsWith("image/")) streamOf(intent) else null
        if (stream == null && text.isNullOrBlank() && subject.isNullOrBlank()) return null
        return Shared(subject, text?.take(MAX_TEXT), stream)
    }

    @Suppress("DEPRECATION")
    private fun streamOf(intent: Intent): Uri? {
        val uri = if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            intent.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
        } ?: intent.clipData?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.uri
        return uri?.takeIf(::isForeignContent)
    }

    /** A content address served by another app. */
    private fun isForeignContent(uri: Uri): Boolean {
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) return false
        val authority = uri.authority ?: return false
        val own = context.packageName
        return authority != own && !authority.startsWith("$own.")
    }

    /** The photo as a JPEG no larger than [MAX_SIDE], upright, or null if it can't be read. */
    private fun loadPhoto(uri: Uri): ByteArray? = try {
        val resolver = context.contentResolver
        val type = resolver.getType(uri)
        if (type != null && !type.startsWith("image/")) {
            null
        } else {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
            val side = maxOf(bounds.outWidth, bounds.outHeight)
            if (side <= 0) {
                null
            } else {
                var sample = 1
                while (side / (sample * 2) >= MAX_SIDE) sample *= 2
                val options = BitmapFactory.Options().apply { inSampleSize = sample }
                val decoded = resolver.openInputStream(uri)?.use {
                    BitmapFactory.decodeStream(it, null, options)
                }
                decoded?.let { encode(upright(fit(it), rotationOf(uri))) }
            }
        }
    } catch (e: Exception) {
        // A photo the sending app can't hand over (revoked access, a broken file) is dropped;
        // any text that came with it is still used.
        null
    } catch (e: OutOfMemoryError) {
        null
    }

    private fun fit(bitmap: Bitmap): Bitmap {
        val side = maxOf(bitmap.width, bitmap.height)
        if (side <= MAX_SIDE) return bitmap
        val scale = MAX_SIDE.toFloat() / side
        val scaled = Bitmap.createScaledBitmap(
            bitmap,
            (bitmap.width * scale).toInt().coerceAtLeast(1),
            (bitmap.height * scale).toInt().coerceAtLeast(1),
            true,
        )
        if (scaled !== bitmap) bitmap.recycle()
        return scaled
    }

    private fun rotationOf(uri: Uri): Int = try {
        context.contentResolver.openInputStream(uri)?.use {
            when (ExifInterface(it).getAttributeInt(ExifInterface.TAG_ORIENTATION, 0)) {
                ExifInterface.ORIENTATION_ROTATE_90 -> 90
                ExifInterface.ORIENTATION_ROTATE_180 -> 180
                ExifInterface.ORIENTATION_ROTATE_270 -> 270
                else -> 0
            }
        } ?: 0
    } catch (e: Exception) {
        0
    }

    private fun upright(bitmap: Bitmap, degrees: Int): Bitmap {
        if (degrees == 0) return bitmap
        val matrix = Matrix().apply { postRotate(degrees.toFloat()) }
        val turned = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
        if (turned !== bitmap) bitmap.recycle()
        return turned
    }

    private fun encode(bitmap: Bitmap): ByteArray {
        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.JPEG, QUALITY, out)
        bitmap.recycle()
        return out.toByteArray()
    }

    private companion object {
        const val CHANNEL = "app.crispai/share"
        const val MAX_SIDE = 2400
        const val QUALITY = 92
        const val MAX_TEXT = 20_000
        val worker = Executors.newSingleThreadExecutor()
    }
}
