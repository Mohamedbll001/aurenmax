package com.aurenmax.ai.scan

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.util.Log
import androidx.camera.core.CameraSelector
import androidx.camera.core.CameraState
import androidx.camera.core.ImageCapture
import androidx.camera.core.Preview
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import androidx.core.view.doOnLayout
import androidx.lifecycle.LiveData
import androidx.lifecycle.Observer
import com.aurenmax.ai.MainActivity
import io.flutter.plugin.common.EventChannel

internal const val CAMERA_TAG = "AurenMaxCamera"

/** One event stream per platform view. All state changes run on the main thread. */
internal class CameraPreview(
    context: Context,
    private val activity: MainActivity,
    private val events: EventChannel,
    private val photo: ImageCapture,
) : EventChannel.StreamHandler {
    val view = PreviewView(context).apply {
        // Flutter composites the guide over this TextureView. In COMPATIBLE mode
        // STREAMING also waits for a frame to reach the preview.
        implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        scaleType = PreviewView.ScaleType.FIT_CENTER
    }
    private val preview = Preview.Builder().build()
    private var provider: ProcessCameraProvider? = null
    private var cameraState: LiveData<CameraState>? = null
    private var sink: EventChannel.EventSink? = null
    private var disposed = false
    private var state = "starting"
    val streaming get() = state == "streaming" && !disposed

    private val streamObserver = Observer<PreviewView.StreamState> { stream ->
        report(if (stream == PreviewView.StreamState.STREAMING) "streaming" else "starting")
    }
    private val cameraObserver = Observer<CameraState> { camera ->
        val error = camera.error
        Log.i(CAMERA_TAG, "camera=${camera.type} error=${error?.code ?: 0}")
        if (error != null) {
            report(
                when (error.code) {
                    CameraState.ERROR_CAMERA_IN_USE, CameraState.ERROR_MAX_CAMERAS_IN_USE -> "busy"
                    CameraState.ERROR_CAMERA_DISABLED -> "disabled"
                    else -> "failed"
                },
            )
        }
    }

    init {
        events.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        events.success(state)
        if (provider != null) return
        view.doOnLayout {
            if (disposed || sink !== events) return@doOnLayout
            Log.i(CAMERA_TAG, "preview=${view.implementationMode} lifecycle=${activity.lifecycle.currentState}")
            val future = try {
                ProcessCameraProvider.getInstance(activity)
            } catch (error: Exception) {
                failed("provider", error)
                return@doOnLayout
            }
            future.addListener({
                if (disposed || sink !== events) return@addListener
                val cameras = try {
                    future.get()
                } catch (error: Exception) {
                    failed("provider", error.cause ?: error)
                    return@addListener
                }
                try {
                    bind(cameras)
                } catch (error: Exception) {
                    failed("bind", error)
                }
            }, ContextCompat.getMainExecutor(activity))
        }
    }

    private fun bind(cameras: ProcessCameraProvider) {
        if (activity.checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            report("denied")
            return
        }
        val front = CameraSelector.DEFAULT_FRONT_CAMERA
        if (!cameras.hasCamera(front)) {
            report("unsupported")
            return
        }
        preview.setSurfaceProvider(view.surfaceProvider)
        val camera = cameras.bindToLifecycle(activity, front, preview, photo)
        provider = cameras
        Log.i(CAMERA_TAG, "front bound")
        cameraState = camera.cameraInfo.cameraState
        cameraState?.observe(activity, cameraObserver)
        view.previewStreamState.observe(activity, streamObserver)
    }

    private fun failed(stage: String, error: Throwable) {
        Log.w(CAMERA_TAG, "$stage failed: ${error.javaClass.simpleName}")
        report(if (error is SecurityException) "denied" else "failed")
    }

    private fun report(next: String) {
        if (disposed || next == state || (state != "starting" && !streaming)) return
        state = next
        Log.i(CAMERA_TAG, "preview=$next")
        sink?.success(next)
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        if (disposed) events.setStreamHandler(null)
    }

    fun dispose() {
        disposed = true
        // Flutter can dispose the AndroidView before cancelling its parent
        // widget's subscription. Keep the channel until that cancel arrives.
        if (sink == null) events.setStreamHandler(null)
        view.previewStreamState.removeObserver(streamObserver)
        cameraState?.removeObserver(cameraObserver)
        provider?.unbind(preview, photo)
        preview.setSurfaceProvider(null)
        Log.i(CAMERA_TAG, "preview released")
    }
}
