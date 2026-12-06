package com.aurenmax.ai.scan

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.view.WindowManager
import com.aurenmax.ai.MainActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformViewFactory
import java.util.concurrent.Executors

internal class ScanBridge(private val activity: MainActivity, engine: FlutterEngine) {
    private val channel = MethodChannel(engine.dartExecutor.binaryMessenger, "aurenmax/scan")
    private val cameras = mutableMapOf<Int, FaceCaptureView>()
    private val vault = PhotoVault(activity)
    private val vaultWorker = Executors.newSingleThreadExecutor()
    private var permissionResult: MethodChannel.Result? = null
    private var secureViews = 0

    init {
        engine.platformViewsController.registry.registerViewFactory(
            "aurenmax/face_camera",
            object : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
                override fun create(context: Context, viewId: Int, args: Any?): FaceCaptureView {
                    return FaceCaptureView(activity) { cameras.remove(viewId) }
                        .also { cameras[viewId] = it }
                }
            },
        )
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "requestCamera" -> requestCamera(result)
                "capture" -> {
                    val view = cameras[call.argument<Int>("view")]
                    if (view == null) result.success(issue("notReady"))
                    else view.capture(call.argument<String>("angle") == "side", result)
                }
                "secureWindow" -> {
                    secureViews = if (call.arguments == true) secureViews + 1
                    else (secureViews - 1).coerceAtLeast(0)
                    val flag = WindowManager.LayoutParams.FLAG_SECURE
                    if (secureViews > 0) activity.window.addFlags(flag)
                    else activity.window.clearFlags(flag)
                    result.success(null)
                }
                "store" -> onVault(result) {
                    vault.store(
                        requireNotNull(call.argument<String>("id")),
                        requireNotNull(call.argument<ByteArray>("front")),
                        requireNotNull(call.argument<ByteArray>("side")),
                    )
                    null
                }
                "read" -> onVault(result) {
                    vault.read(
                        requireNotNull(call.argument<String>("id")),
                        requireNotNull(call.argument<String>("angle")),
                    )
                }
                "erase" -> onVault(result) {
                    vault.erase(requireNotNull(call.arguments as? String))
                    null
                }
                "reset" -> onVault(result) { vault.reset(); null }
                else -> result.notImplemented()
            }
        }
    }

    private fun onVault(result: MethodChannel.Result, action: () -> Any?) {
        vaultWorker.execute {
            try {
                val output = action()
                activity.runOnUiThread { result.success(output) }
            } catch (_: Exception) {
                activity.runOnUiThread { result.error("vaultUnavailable", null, null) }
            }
        }
    }

    private fun requestCamera(result: MethodChannel.Result) {
        when {
            !activity.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_FRONT) ->
                result.success("unsupported")
            activity.checkSelfPermission(Manifest.permission.CAMERA) ==
                PackageManager.PERMISSION_GRANTED -> result.success("granted")
            permissionResult != null -> result.success("denied")
            else -> {
                permissionResult = result
                activity.requestPermissions(arrayOf(Manifest.permission.CAMERA), CAMERA_REQUEST)
            }
        }
    }

    fun permissions(requestCode: Int, grants: IntArray) {
        if (requestCode != CAMERA_REQUEST) return
        permissionResult?.success(
            if (grants.firstOrNull() == PackageManager.PERMISSION_GRANTED) "granted" else "denied",
        )
        permissionResult = null
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        permissionResult?.success("denied")
        permissionResult = null
        cameras.values.toList().forEach { it.dispose() }
        activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        vaultWorker.shutdown()
    }

    private companion object {
        const val CAMERA_REQUEST = 7451
    }
}
