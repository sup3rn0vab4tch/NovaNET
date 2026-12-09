package dev.supernova.novanet.data

import android.content.Context
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class FavoriteEntry(
    val ip: String,
    val label: String,
    val timestamp: String,
    val pinned: Boolean
)

class FavoritesStore(context: Context) {
    private val file = File(context.filesDir, "favorites.txt")
    private val fmt = SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.US)

    fun list(): List<FavoriteEntry> {
        if (!file.exists()) return emptyList()
        return file.readLines()
            .mapNotNull { line ->
                val p = line.trim().split("|")
                if (p.size >= 4 && p[0].isNotBlank()) {
                    FavoriteEntry(
                        ip = p[0].trim(),
                        label = p[1].trim().ifEmpty { "Recent" },
                        timestamp = p[2].trim(),
                        pinned = p[3].trim() == "1"
                    )
                } else null
            }
            .sortedWith(compareByDescending<FavoriteEntry> { it.pinned }.thenBy { it.label.lowercase() })
    }

    fun labelMap(): Map<String, String> =
        list().filter { it.label.isNotBlank() && it.label != "Recent" }
            .associate { it.ip to it.label }

    fun save(ip: String, label: String, pinned: Boolean) {
        val cleanIp = ip.trim()
        if (cleanIp.isEmpty()) return
        val cleanLabel = label.replace("|", "-").trim().ifEmpty { if (pinned) cleanIp else "Recent" }
        val existing = list().toMutableList()
        val prev = existing.find { it.ip.equals(cleanIp, ignoreCase = true) }
        if (!pinned && prev != null && prev.pinned) return
        existing.removeAll { it.ip.equals(cleanIp, ignoreCase = true) }
        existing.add(0, FavoriteEntry(cleanIp, cleanLabel, fmt.format(Date()), pinned))
        val pinnedList = existing.filter { it.pinned }
        val recentList = existing.filter { !it.pinned }.take(10)
        writeAll(pinnedList + recentList)
    }

    fun update(oldIp: String, newIp: String, newLabel: String, pinned: Boolean = true) {
        val cleanNew = newIp.trim().ifEmpty { oldIp }
        val existing = list().toMutableList()
        existing.removeAll { it.ip.equals(oldIp, ignoreCase = true) || it.ip.equals(cleanNew, ignoreCase = true) }
        existing.add(0, FavoriteEntry(cleanNew, newLabel.replace("|", "-").trim().ifEmpty { cleanNew }, fmt.format(Date()), pinned))
        writeAll(existing)
    }

    fun delete(ip: String) {
        val remaining = list().filterNot { it.ip.equals(ip, ignoreCase = true) }
        writeAll(remaining)
    }

    fun clearRecents() {
        writeAll(list().filter { it.pinned })
    }

    fun exportText(): String = if (file.exists()) file.readText() else ""

    private fun writeAll(entries: List<FavoriteEntry>) {
        file.writeText(entries.joinToString("\n") { e ->
            "${e.ip}|${e.label}|${e.timestamp}|${if (e.pinned) "1" else "0"}"
        })
    }
}
