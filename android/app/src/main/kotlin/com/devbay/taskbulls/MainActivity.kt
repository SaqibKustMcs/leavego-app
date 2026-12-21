package com.devbay.taskbulls

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import kotlin.system.exitProcess

class MainActivity : FlutterActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        if (shouldRestartAfterApkUpdate()) {
            restartProcessAfterApkUpdate()
            return
        }
        super.onCreate(savedInstanceState)
        recordInstalledApkFingerprint()
    }

    override fun onNewIntent(intent: Intent) {
        if (shouldRestartAfterApkUpdate()) {
            restartProcessAfterApkUpdate()
            return
        }
        super.onNewIntent(intent)
        setIntent(intent)
    }

    override fun onResume() {
        super.onResume()
        if (shouldRestartAfterApkUpdate()) {
            restartProcessAfterApkUpdate()
            return
        }
        recordInstalledApkFingerprint()
    }

    private fun restartPrefs() =
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private fun apkFingerprint(): String? {
        return try {
            @Suppress("DEPRECATION")
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                packageManager.getPackageInfo(packageName, 0)
            }
            val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                @Suppress("DEPRECATION")
                info.versionCode.toLong()
            }
            "${versionCode}_${info.lastUpdateTime}"
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    private fun shouldRestartAfterApkUpdate(): Boolean {
        val current = apkFingerprint() ?: return false
        val previous = restartPrefs().getString(KEY_APK_FINGERPRINT, null) ?: return false
        return previous != current
    }

    private fun recordInstalledApkFingerprint() {
        val current = apkFingerprint() ?: return
        // commit() — apply() can lose the write before exitProcess() and cause a restart loop.
        restartPrefs().edit().putString(KEY_APK_FINGERPRINT, current).commit()
    }

    private fun restartProcessAfterApkUpdate() {
        recordInstalledApkFingerprint()
        val launch = packageManager.getLaunchIntentForPackage(packageName) ?: return
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
        startActivity(launch)
        finishAffinity()
        exitProcess(0)
    }

    companion object {
        private const val PREFS_NAME = "taskbulls_app_restart"
        private const val KEY_APK_FINGERPRINT = "apk_fingerprint"
    }
}