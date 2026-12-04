package com.noonshield.app

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.noonshield/control"

    // Always Open: Calling, Texting-only, Music Players & Work Apps
    private val alwaysOpenKeywords = listOf(
        // Calling & Contacts
        "dialer", "phone", "incallui", "contacts", "truecaller",
        // Messaging / Texting only
        "whatsapp", "messenger", "orca", "telegram", "signal", "sms", "mms", "messages",
        // Music Players
        "music", "spotify", "gaana", "jiosaavn", "wynk", "apple.android.music",
        "amazon.mp3", "soundcloud", "audiomack", "player", "poweramp", "vlc",
        // Work & Productivity (LinkedIn, Excel, Docs, Office, Meetings)
        "linkedin", "excel", "docs", "sheets", "slides", "word", "powerpoint",
        "office", "drive", "dropbox", "notion", "trello", "asana", "jira",
        "gmail", "mail", "outlook", "calendar", "slack", "teams", "zoom", "meet",
        "adobe.reader", "acrobat", "notes", "keep"
    )

    // Blocked at 12:00 PM: Social Media, Video Entertainment & Games
    private val blocked12PmKeywords = listOf(
        "instagram", "facebook", "katana", "twitter", "x.com", "reddit",
        "snapchat", "tiktok", "musically", "threads", "pinterest", "tumblr",
        "youtube", "netflix", "primevideo", "hotstar", "jiocinema", "sonyliv",
        "zee5", "mxplayer", "twitch", "kick", "crunchyroll", "disney",
        "game", "pubg", "bgmi", "freefire", "roblox", "clash", "candycrush",
        "minecraft", "valorant", "steam", "epicgames", "ludo", "chess"
    )

    // Core system UI/settings packages that must never be locked out
    private val coreSystemExemptions = listOf(
        "com.android.settings",
        "com.android.systemui",
        "launcher",
        "trebuchet",
        "nexuslauncher",
        "miui.home",
        "oneplus.launcher",
        "sec.android.app.launcher"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                val prefs = getSharedPreferences("noonshield_prefs", Context.MODE_PRIVATE)
                when (call.method) {
                    "scanInstalledApps" -> {
                        result.success(detectAndClassifyApps())
                    }
                    "hasUsageStatsPermission" -> {
                        result.success(checkUsageStatsPermission())
                    }
                    "openUsageStatsSettings" -> {
                        startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                        result.success(true)
                    }
                    "openAccessibilitySettings" -> {
                        startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                        result.success(true)
                    }
                    "saveRules" -> {
                        val scheduleEnabled = call.argument<Boolean>("scheduleEnabled") ?: true
                        val autoSiteBlockEnabled =
                            call.argument<Boolean>("autoSiteBlockEnabled") ?: true
                        val startHour = call.argument<Int>("startHour") ?: 12
                        val endHour = call.argument<Int>("endHour") ?: 21
                        val blockedPackages =
                            call.argument<List<String>>("blockedPackages") ?: emptyList()
                        val inbuilt1HrPackages =
                            call.argument<List<String>>("inbuilt1HrPackages") ?: emptyList()
                        val alwaysOpenPackages =
                            call.argument<List<String>>("alwaysOpenPackages") ?: emptyList()

                        prefs.edit()
                            .putBoolean("scheduleEnabled", scheduleEnabled)
                            .putBoolean("autoSiteBlockEnabled", autoSiteBlockEnabled)
                            .putInt("startHour", startHour)
                            .putInt("endHour", endHour)
                            .putStringSet("blockedPackages", blockedPackages.toSet())
                            .putStringSet("inbuilt1HrPackages", inbuilt1HrPackages.toSet())
                            .putStringSet("alwaysOpenPackages", alwaysOpenPackages.toSet())
                            .apply()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun checkUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                packageName
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun getTodayUsageMinutesMap(): Map<String, Int> {
        if (!checkUsageStatsPermission()) return emptyMap()
        val usageStatsManager =
            getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val startMillis = cal.timeInMillis
        val endMillis = System.currentTimeMillis()

        val aggregated = usageStatsManager.queryAndAggregateUsageStats(startMillis, endMillis)
        val minutesMap = HashMap<String, Int>()
        for ((pkg, stats) in aggregated) {
            val mins = (stats.totalTimeInForeground / 60000L).toInt()
            minutesMap[pkg] = mins
        }
        return minutesMap
    }

    private fun detectAndClassifyApps(): List> {
        val pm = packageManager
        val mainIntent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }

        val resolveInfos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(mainIntent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(mainIntent, 0)
        }

        val usageToday = getTodayUsageMinutesMap()
        val ownPkg = packageName
        val seen = HashSet<String>()
        val output = mutableListOf>()

        for (info in resolveInfos) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (pkg == ownPkg || !seen.add(pkg)) continue
            val lowerPkg = pkg.lowercase(Locale.ROOT)
            if (coreSystemExemptions.any { lowerPkg.contains(it) }) continue

            val appInfo: ApplicationInfo = try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getApplicationInfo(pkg, PackageManager.ApplicationInfoFlags.of(0))
                } else {
                    @Suppress("DEPRECATION")
                    pm.getApplicationInfo(pkg, 0)
                }
            } catch (_: Exception) {
                continue
            }

            val label = pm.getApplicationLabel(appInfo).toString()
            val combined = "${label.lowercase(Locale.ROOT)}$lowerPkg"
            val isSystemApp = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0

            val isAlwaysOpen = alwaysOpenKeywords.any { combined.contains(it) } ||
                (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                    (appInfo.category == ApplicationInfo.CATEGORY_PRODUCTIVITY ||
                        appInfo.category == ApplicationInfo.CATEGORY_AUDIO))

            val isBlocked12Pm = !isAlwaysOpen && (
                blocked12PmKeywords.any { combined.contains(it) } ||
                    (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                        (appInfo.category == ApplicationInfo.CATEGORY_SOCIAL ||
                            appInfo.category == ApplicationInfo.CATEGORY_VIDEO ||
                            appInfo.category == ApplicationInfo.CATEGORY_GAME))
                )

            val policy: String
            val categoryLabel: String

            when {
                isAlwaysOpen -> {
                    policy = "ALWAYS_OPEN"
                    categoryLabel = "Work / Music / Calling & Text"
                }
                isBlocked12Pm -> {
                    policy = "BLOCKED_12PM"
                    categoryLabel = "Social / Video / Games"
                }
                isSystemApp -> {
                    policy = "INBUILT_1HR"
                    categoryLabel = "Inbuilt App (1h/day max)"
                }
                else -> {
                    policy = "ALWAYS_OPEN"
                    categoryLabel = "Utility / General"
                }
            }

            output.add(
                mapOf(
                    "name" to label,
                    "packageName" to pkg,
                    "category" to categoryLabel,
                    "policy" to policy,
                    "usedMinutesToday" to (usageToday[pkg] ?: 0)
                )
            )
        }

        return output.sortedBy { it["name"] as String }
    }
}