package com.yeudaby.crispai

import android.content.Context
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * `app.crispai/home`: the app tells Android what is cooking and what is in the book, for the
 * home-screen widgets ([CookingWidget], [BookWidget]) and the launcher's "continue cooking"
 * shortcut. The Dart side is lib/core/home_surfaces.dart.
 */
class HomeSurfaces(private val context: Context, messenger: BinaryMessenger) {
    private val store = HomeStore(context)
    private val channel = MethodChannel(messenger, "app.crispai/home")

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "setCooking" -> {
                    val cooking = call.arguments as? Map<*, *>
                    store.saveCooking(cooking)
                    CookingWidget.refresh(context)
                    updateContinueShortcut(store.cooking)
                    result.success(null)
                }
                "setBook" -> {
                    store.saveBook(call.arguments as? List<*> ?: emptyList<Any>())
                    BookWidget.refresh(context)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() = channel.setMethodCallHandler(null)

    /** Long-press the app icon: "continue cooking <recipe>" while one is open in chef mode. */
    private fun updateContinueShortcut(cooking: CookingState?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) return
        val manager = context.getSystemService(ShortcutManager::class.java) ?: return
        val key = cooking?.let { "${it.recipeId}|${it.title}" }
        if (key == store.shortcutRecipe) return
        try {
            if (cooking == null) {
                manager.removeDynamicShortcuts(listOf(CONTINUE_ID))
            } else {
                val shortcut =
                    ShortcutInfo.Builder(context, CONTINUE_ID)
                        .setShortLabel(cooking.title.ifBlank { "…" }.take(SHORT_LABEL_MAX))
                        .setLongLabel(
                            context
                                .getString(R.string.shortcut_continue_long, cooking.title)
                                .take(LONG_LABEL_MAX)
                        )
                        .setIcon(Icon.createWithResource(context, R.drawable.ic_shortcut_cook))
                        .setIntent(DeepLinks.intent(context, "/r/${cooking.recipeId}/cook"))
                        .setRank(0)
                        .build()
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    manager.pushDynamicShortcut(shortcut)
                } else {
                    manager.setDynamicShortcuts(listOf(shortcut))
                }
            }
            store.shortcutRecipe = key
        } catch (e: IllegalStateException) {
            // Rate-limited or the launcher is busy: the next change tries again.
        } catch (e: IllegalArgumentException) {
            // Over the launcher's shortcut limit; nothing to show then.
        }
    }

    private companion object {
        const val CONTINUE_ID = "continue_cooking"
        const val SHORT_LABEL_MAX = 25
        const val LONG_LABEL_MAX = 60
    }
}
