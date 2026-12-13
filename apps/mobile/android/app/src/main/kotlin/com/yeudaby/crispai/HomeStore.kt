package com.yeudaby.crispai

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject

/** What the widgets show, as the app last sent it (see lib/core/home_surfaces.dart). */
data class CookingState(
    val recipeId: String,
    val title: String,
    val stepNumber: Int,
    val stepCount: Int,
    val stepText: String,
    val updatedAtMillis: Long,
    val timers: List<TimerState>,
)

/** Running when [endsAtMillis] is set; paused otherwise, with [remainingSeconds] left. */
data class TimerState(val label: String, val remainingSeconds: Long, val endsAtMillis: Long?)

data class BookPickState(val id: String, val title: String, val minutes: Int?, val photoPath: String?)

/** The widgets' data, kept in the app's own SharedPreferences so widgets work while the app is closed. */
class HomeStore(context: Context) {
    private val prefs: SharedPreferences =
        context.applicationContext.getSharedPreferences("crispai_home", Context.MODE_PRIVATE)

    val cooking: CookingState?
        get() =
            prefs.getString(KEY_COOKING, null)?.let {
                runCatching { cookingFrom(JSONObject(it)) }.getOrNull()
            }

    fun saveCooking(json: Map<*, *>?) {
        prefs.edit().apply {
            if (json == null) remove(KEY_COOKING) else putString(KEY_COOKING, JSONObject(json).toString())
        }.apply()
    }

    val book: List<BookPickState>
        get() =
            prefs.getString(KEY_BOOK, null)?.let { raw ->
                runCatching {
                    val array = JSONArray(raw)
                    (0 until array.length()).map { i ->
                        val o = array.getJSONObject(i)
                        BookPickState(
                            id = o.getString("id"),
                            title = o.optString("title"),
                            minutes = if (o.isNull("minutes")) null else o.optInt("minutes"),
                            photoPath = if (o.isNull("photoPath")) null else o.optString("photoPath"),
                        )
                    }
                }.getOrNull()
            } ?: emptyList()

    fun saveBook(json: List<*>) {
        prefs.edit().putString(KEY_BOOK, JSONArray(json).toString()).apply()
    }

    /** How many times "another recipe" was tapped, added to today's pick. */
    var bookShift: Int
        get() = prefs.getInt(KEY_BOOK_SHIFT, 0)
        set(value) = prefs.edit().putInt(KEY_BOOK_SHIFT, value).apply()

    /** The recipe of the last "continue cooking" shortcut, so it is only re-sent on a change. */
    var shortcutRecipe: String?
        get() = prefs.getString(KEY_SHORTCUT, null)
        set(value) = prefs.edit().putString(KEY_SHORTCUT, value).apply()

    private fun cookingFrom(o: JSONObject): CookingState {
        val timers = o.optJSONArray("timers") ?: JSONArray()
        return CookingState(
            recipeId = o.getString("recipeId"),
            title = o.optString("title"),
            stepNumber = o.optInt("stepNumber", 1),
            stepCount = o.optInt("stepCount", 1),
            stepText = o.optString("stepText"),
            updatedAtMillis = o.optLong("updatedAtMillis"),
            timers =
                (0 until timers.length()).map { i ->
                    val t = timers.getJSONObject(i)
                    TimerState(
                        label = t.optString("label"),
                        remainingSeconds = t.optLong("remainingSeconds"),
                        endsAtMillis = if (t.isNull("endsAtMillis")) null else t.optLong("endsAtMillis"),
                    )
                },
        )
    }

    private companion object {
        const val KEY_COOKING = "cooking"
        const val KEY_BOOK = "book"
        const val KEY_BOOK_SHIFT = "book_shift"
        const val KEY_SHORTCUT = "shortcut_recipe"
    }
}
