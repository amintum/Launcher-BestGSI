package dev.bestgsi.launcher.theme

import android.app.WallpaperManager
import android.content.Context
import android.util.Log
import dev.bestgsi.launcher.ui.decodeSampled
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.File

/** Sets the image as both the home screen and lock screen wallpaper of the device. */
object DeviceWallpaper {
    suspend fun apply(
        context: Context,
        file: File?,
    ): Boolean {
        if (file == null) return false
        return withContext(Dispatchers.IO) {
            runCatching {
                val manager = WallpaperManager.getInstance(context)
                if (!manager.isWallpaperSupported || !manager.isSetWallpaperAllowed) return@runCatching false
                val side = maxOf(context.resources.displayMetrics.widthPixels, context.resources.displayMetrics.heightPixels)
                val bitmap = decodeSampled(file, side, maxBytes = 64L * 1024 * 1024) ?: return@runCatching false
                manager.setBitmap(bitmap, null, true, WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK)
                true
            }.onFailure { Log.w("wallpaper", "couldn't set the device wallpaper", it) }.getOrDefault(false)
        }
    }
}
