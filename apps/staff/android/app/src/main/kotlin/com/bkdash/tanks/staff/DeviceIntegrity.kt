package com.bkdash.tanks.staff

import android.os.Build
import java.io.File

/**
 * Best-effort root indicators for the informational warning of design/04.
 *
 * This signal can be bypassed and must never be used as a security control;
 * the app and server keep enforcing their own checks. Any read failure answers
 * false so the warning can never crash or block startup.
 */
internal object DeviceIntegrity {
    private val rootPaths = listOf(
        "/system/bin/su",
        "/system/xbin/su",
        "/sbin/su",
        "/su/bin/su",
        "/system/sd/xbin/su",
        "/system/bin/failsafe/su",
        "/data/local/su",
        "/data/local/bin/su",
        "/data/local/xbin/su",
        "/system/app/Superuser.apk",
        "/system/xbin/daemonsu",
        "/sbin/.magisk",
        "/data/adb/magisk",
        "/data/adb/modules",
    )

    fun isRooted(): Boolean = runCatching {
        hasTestKeys() || rootPaths.any { File(it).exists() }
    }.getOrDefault(false)

    private fun hasTestKeys(): Boolean {
        val tags = Build.TAGS ?: return false
        return tags.contains("test-keys")
    }
}
