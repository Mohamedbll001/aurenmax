package com.aurenmax.ai

import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

internal class ProgressShareBridge(private val activity: MainActivity, engine: FlutterEngine) {
    private val worker = Executors.newSingleThreadExecutor()
    private val channel = MethodChannel(engine.dartExecutor.binaryMessenger, "aurenmax/share")

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method != "shareProgressCard") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val png = call.arguments as? ByteArray
            if (png == null || png.size !in PNG_HEADER.size..3_000_000 ||
                !png.copyOfRange(0, PNG_HEADER.size).contentEquals(PNG_HEADER)
            ) {
                result.error("shareUnavailable", null, null)
                return@setMethodCallHandler
            }
            worker.execute {
                val file = runCatching { stage(png) }.getOrNull()
                activity.runOnUiThread {
                    try {
                        if (file == null || activity.isFinishing || activity.isDestroyed) {
                            throw IOException("Share unavailable")
                        }
                        val uri = FileProvider.getUriForFile(
                            activity, "${activity.packageName}.progress-share", file,
                        )
                        val intent = Intent(Intent.ACTION_SEND).apply {
                            type = "image/png"
                            putExtra(Intent.EXTRA_STREAM, uri)
                            clipData = ClipData.newUri(activity.contentResolver, "AurenMax", uri)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        activity.startActivity(Intent.createChooser(intent, null))
                        result.success(null)
                    } catch (_: Exception) {
                        file?.delete()
                        result.error("shareUnavailable", null, null)
                    }
                }
            }
        }
    }

    private fun stage(png: ByteArray): File {
        val folder = File(activity.cacheDir, "progress-shares")
        if (!folder.isDirectory && !folder.mkdirs()) throw IOException("Share cache unavailable")
        val cutoff = System.currentTimeMillis() - 86_400_000
        folder.listFiles()?.sortedByDescending { it.lastModified() }?.forEachIndexed { index, file ->
            if (index >= 20 || file.lastModified() < cutoff) file.delete()
        }
        return File(folder, "AurenMax-${UUID.randomUUID()}.png").also { it.writeBytes(png) }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }

    private companion object {
        val PNG_HEADER = byteArrayOf(0x89.toByte(), 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a)
    }
}
