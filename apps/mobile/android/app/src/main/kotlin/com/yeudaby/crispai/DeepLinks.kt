package com.yeudaby.crispai

import android.content.Context
import android.content.Intent
import android.net.Uri

/**
 * Links that open a screen inside the app: `crispai://open/<route>`. Launcher shortcuts and
 * home-screen widgets use them, and Flutter hands the route to go_router
 * (`flutter_deeplinking_enabled` in the manifest).
 *
 * MainActivity is exported (it is the launcher activity), so any app could start it with a
 * link. [allow] lets through only the few routes our own shortcuts and widgets use, and drops
 * anything else before Flutter sees it.
 */
object DeepLinks {
    private const val SCHEME = "crispai"
    private const val HOST = "open"

    private val routes =
        listOf(
            Regex("^/search$"),
            Regex("^/saved$"),
            Regex("^/new$"),
            Regex("^/activity$"),
            Regex("^/r/[A-Za-z0-9_-]{1,80}(/cook)?$"),
        )

    /** The link for [route], such as "/r/b_12/cook" or "/saved?view=book". */
    fun uri(route: String): Uri = Uri.parse("$SCHEME://$HOST$route")

    /** An intent that opens [route] in the app, for a shortcut or a widget tap. */
    fun intent(context: Context, route: String): Intent =
        Intent(Intent.ACTION_VIEW, uri(route), context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)

    fun allowed(uri: Uri): Boolean {
        if (uri.scheme != SCHEME || uri.host != HOST) return false
        val path = uri.path ?: return false
        if (routes.none { it.matches(path) }) return false
        val query = uri.query ?: return true
        // Only the book's own "which half" switch takes a query.
        return path == "/saved" && (query == "view=book" || query == "view=saved")
    }

    /** Drops a link that is not one of ours, so the app opens on its home screen instead. */
    fun clean(intent: Intent?) {
        val data = intent?.data ?: return
        if (!allowed(data)) intent.setData(null)
    }
}
