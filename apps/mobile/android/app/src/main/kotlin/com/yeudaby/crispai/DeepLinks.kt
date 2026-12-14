package com.yeudaby.crispai

import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri

/**
 * Links that open a screen inside the app: `crispai://open/<route>`. Launcher shortcuts and
 * home-screen widgets use them, and Flutter hands the route to go_router
 * (`flutter_deeplinking_enabled` in the manifest).
 *
 * Website links open here too (Android App Links, docs/deep-links.md): the manifest claims
 * some paths on the Crispai hosts, Android checks /.well-known/assetlinks.json on each host, and
 * Flutter translates the website path into the app's (lib/app/app_links.dart).
 *
 * MainActivity is exported (it is the launcher activity), so any app could start it with a
 * link. [allowed] lets through only the few routes our own shortcuts and widgets use and the
 * website paths the app can show, and drops anything else before Flutter sees it.
 */
object DeepLinks {
    private const val SCHEME = "crispai"
    private const val HOST = "open"

    /** Hosts whose links open in the app. Keep in step with the manifest's App Links filters. */
    private val webHosts =
        setOf("app.crispai.yeudaby.com", "staging.crispai.yeudaby.com", "crispai.yeudaby.com")

    /** Website paths the app has a screen for (lib/app/app_links.dart). */
    private val webRoutes =
        listOf(
            Regex("^/?$"),
            Regex("^/r/[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}(-[^/]{0,200})?(/[a-z]{1,20})?/?$"),
            Regex("^/@[^/]{1,64}/?$"),
            Regex("^/(search|saved|new|feed|settings|settings/profile|recipes)/?$"),
            Regex("^/(recipes|diets)/[^/]{1,80}/?$"),
        )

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

    /** True for a website link the app can show. */
    fun isWebLink(uri: Uri): Boolean {
        val host = uri.host?.lowercase() ?: return false
        if (uri.scheme != "https" || host !in webHosts) return false
        if (uri.port != -1 && uri.port != 443) return false
        val path = uri.path ?: ""
        return webRoutes.any { it.matches(path) }
    }

    fun allowed(uri: Uri): Boolean {
        if (isWebLink(uri)) return true
        if (uri.scheme != SCHEME || uri.host != HOST) return false
        val path = uri.path ?: return false
        if (routes.none { it.matches(path) }) return false
        val query = uri.query ?: return true
        // Only the book's own "which half" switch takes a query.
        return path == "/saved" && (query == "view=book" || query == "view=saved")
    }

    /**
     * Drops a link that is not one of ours, so the app opens on its home screen instead. A page
     * of our website that the app has no screen for goes to the browser.
     */
    fun clean(context: Context, intent: Intent?) {
        val data = intent?.data ?: return
        if (allowed(data)) return
        intent.setData(null)
        val host = data.host?.lowercase() ?: return
        if (data.scheme == "https" && host in webHosts) openInBrowser(context, data)
    }

    /**
     * Opens [uri] in a browser, never in this app (which may claim the same host). Uses the
     * default browser, or a chooser without this app when there is none.
     */
    private fun openInBrowser(context: Context, uri: Uri) {
        val view =
            Intent(Intent.ACTION_VIEW, uri)
                .addCategory(Intent.CATEGORY_BROWSABLE)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val probe =
            Intent(Intent.ACTION_VIEW, Uri.parse("https://example.com/"))
                .addCategory(Intent.CATEGORY_BROWSABLE)
        val browser =
            context.packageManager
                .resolveActivity(probe, PackageManager.MATCH_DEFAULT_ONLY)
                ?.activityInfo
                ?.packageName
        val intent =
            if (browser != null && browser != "android" && browser != context.packageName) {
                view.setPackage(browser)
            } else {
                Intent.createChooser(view, null)
                    .putExtra(
                        Intent.EXTRA_EXCLUDE_COMPONENTS,
                        arrayOf(ComponentName(context, MainActivity::class.java)),
                    )
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
        try {
            context.startActivity(intent)
        } catch (e: ActivityNotFoundException) {
            // No browser: the app stays on its home screen.
        }
    }
}
