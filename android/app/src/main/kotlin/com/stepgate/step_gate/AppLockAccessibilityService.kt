package com.noonshield.app

import android.accessibilityservice.AccessibilityService
import android.app.usage.UsageStatsManager
import android.content.Context
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import java.util.Calendar
import java.util.Locale

class AppLockAccessibilityService : AccessibilityService() {

    private val browserPackages = setOf(
        "com.android.chrome",
        "org.mozilla.firefox",
        "com.microsoft.emmx",
        "com.brave.browser",
        "com.opera.browser",
        "com.opera.mini.native",
        "com.sec.android.app.sbrowser",
        "com.duckduckgo.mobile.android",
        "com.vivaldi.browser"
    )

    private val pornKeywords = listOf(
        "porn", "xxx", "nsfw", "xvideos", "pornhub", "xnxx",
        "redtube", "youporn", "brazzers", "onlyfans", "cam4",
        "chaturbate", "hentai", "nude", "erotic", "escort"
    )

    private val gamingSiteKeywords = listOf(
        "poki", "y8", "miniclip", "roblox.com", "steamgames",
        "itch.io", "addictinggames", "armorgames", "kongregate",
        "friv", "crazygames", "coolmathgames", "browsergame",
        "online-games", "free-games", "game-skin", "aimbot", "cheat"
    )

    private val riskyUntrustedKeywords = listOf(
        "casino", "betting", "poker", "gambling", "sportsbook",
        "phishing", "free-crypto", "airdrop-claim", "wallet-verify",
        "torrent", "piratebay", "1337x", "yts.", "fmovies",
        "crack-download", "keygen", "warez"
    )

    private val untrustedTlds = listOf(
        ".xxx", ".adult", ".porn", ".sex",
        ".xyz", ".top", ".click", ".loan", ".work",
        ".zip", ".mov", ".gq", ".tk", ".ml", ".ga", ".cf"
    )

    private var activeInbuiltPkg: String? = null
    private var activeInbuiltSessionStartMs: Long = 0L

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        val pkg = event.packageName?.toString() ?: return
        val prefs = getSharedPreferences("noonshield_prefs", Context.MODE_PRIVATE)

        // 1. Automatic browser site blocking (porn, untrusted, gaming, piracy/gambling) — no VPN
        val autoSiteBlock = prefs.getBoolean("autoSiteBlockEnabled", true)
        if (autoSiteBlock && browserPackages.contains(pkg)) {
            val extractedUrl = extractUrlFromWindow(rootInActiveWindow)
            if (extractedUrl != null && isSiteBlockedAutomatically(extractedUrl)) {
                performGlobalAction(GLOBAL_ACTION_BACK)
                return
            }
        }

        // 2. Always-Open apps (Music, Calling, Text-only WhatsApp/Messenger, Work LinkedIn/Excel/Docs)
        val alwaysOpen = prefs.getStringSet("alwaysOpenPackages", emptySet()) ?: emptySet()
        if (alwaysOpen.contains(pkg)) {
            activeInbuiltPkg = null
            return
        }

        // 3. Inbuilt / System apps: allowed up to 60 minutes (1 hour) per day
        val inbuilt1Hr = prefs.getStringSet("inbuilt1HrPackages", emptySet()) ?: emptySet()
        if (inbuilt1Hr.contains(pkg)) {
            val usedMillis = getTodayForegroundMillis(pkg)
            if (activeInbuiltPkg != pkg) {
                activeInbuiltPkg = pkg
                activeInbuiltSessionStartMs = System.currentTimeMillis()
            }
            val currentSessionMillis = System.currentTimeMillis() - activeInbuiltSessionStartMs
            val effectiveUsedMillis = maxOf(usedMillis, currentSessionMillis)
            val oneHourMillis = 60L * 60L * 1000L

            if (effectiveUsedMillis >= oneHourMillis) {
                performGlobalAction(GLOBAL_ACTION_HOME)
                return
            }
        } else {
            activeInbuiltPkg = null
        }

        // 4. Social Media, Video Entertainment & Games: closed from 12:00 PM to 9:00 PM
        val scheduleEnabled = prefs.getBoolean("scheduleEnabled", true)
        if (!scheduleEnabled) return

        val startHour = prefs.getInt("startHour", 12)
        val endHour = prefs.getInt("endHour", 21)
        val currentHour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)

        if (currentHour in startHour until endHour) {
            val blocked = prefs.getStringSet("blockedPackages", emptySet()) ?: emptySet()
            if (blocked.contains(pkg)) {
                performGlobalAction(GLOBAL_ACTION_HOME)
            }
        }
    }

    private fun getTodayForegroundMillis(targetPkg: String): Long {
        return try {
            val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val stats = usm.queryAndAggregateUsageStats(cal.timeInMillis, System.currentTimeMillis())
            stats[targetPkg]?.totalTimeInForeground ?: 0L
        } catch (_: Exception) {
            0L
        }
    }

    private fun isSiteBlockedAutomatically(rawUrl: String): Boolean {
        val target = rawUrl.lowercase(Locale.ROOT).trim()
        if (target.isEmpty()) return false
        val host = target
            .removePrefix("https://")
            .removePrefix("http://")
            .substringBefore("/")
            .substringBefore("?")
            .substringBefore(":")

        if (pornKeywords.any { target.contains(it) }) return true
        if (gamingSiteKeywords.any { target.contains(it) }) return true
        if (riskyUntrustedKeywords.any { target.contains(it) }) return true
        if (untrustedTlds.any { host.endsWith(it) }) return true

        if (target.startsWith("http://") &&
            (target.contains("login") || target.contains("signin") || target.contains("verify"))
        ) {
            return true
        }
        return false
    }

    private fun extractUrlFromWindow(root: AccessibilityNodeInfo?): String? {
        if (root == null) return null
        val queue = ArrayDeque<AccessibilityNodeInfo>()
        queue.add(root)

        while (queue.isNotEmpty()) {
            val node = queue.removeFirst()
            val cls = node.className?.toString() ?: ""
            val txt = node.text?.toString()
            if (!txt.isNullOrBlank() && (cls.contains("EditText") || !txt.contains(" "))) {
                if (txt.startsWith("http://") ||
                    txt.startsWith("https://") ||
                    (txt.contains(".") && !txt.contains(" "))
                ) {
                    return txt
                }
            }
            for (i in 0 until node.childCount) {
                node.getChild(i)?.let { queue.add(it) }
            }
        }
        return null
    }

    override fun onInterrupt() {}
}