package com.aurenmax.ai.scan

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageFormat
import android.graphics.Matrix
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.util.Size
import android.view.View
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.core.content.ContextCompat
import com.aurenmax.ai.MainActivity
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/** JPEG pixels and estimates stay in memory until the user chooses to save. */
internal class FaceCaptureView(
    context: Context,
    activity: MainActivity,
    events: EventChannel,
    private val onDispose: () -> Unit,
) : PlatformView {
    private val cameraPhoto = ImageCapture.Builder()
        .setResolutionSelector(
            ResolutionSelector.Builder()
                .setResolutionStrategy(
                    ResolutionStrategy(
                        Size(960, 720),
                        ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER,
                    ),
                )
                .build(),
        )
        .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
        .build()
    private val preview = CameraPreview(context, activity, events, cameraPhoto)
    // Detector initialization can fail independently of the camera. Defer it
    // until capture so the platform view can always report preview state.
    // Contour mode can return only the dominant face. Count faces first
    // without requesting landmarks that the quality gate does not use.
    private val faces = lazy {
        FaceDetection.getClient(
            FaceDetectorOptions.Builder()
                .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_ACCURATE)
                .build(),
        )
    }
    private val contours = lazy {
        FaceDetection.getClient(
            FaceDetectorOptions.Builder()
                .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_ACCURATE)
                .setLandmarkMode(FaceDetectorOptions.LANDMARK_MODE_ALL)
                .setContourMode(FaceDetectorOptions.CONTOUR_MODE_ALL)
                .build(),
        )
    }
    private val main = ContextCompat.getMainExecutor(activity)
    private val worker = Executors.newSingleThreadExecutor()
    private val handler = Handler(Looper.getMainLooper())
    private var pending: MethodChannel.Result? = null
    private var disposed = false
    private var timedOut = false
    private val captureTimeout = Runnable {
        // Finishing a channel call cannot cancel an in-flight detector task.
        // Only a fresh platform view may start the next capture.
        timedOut = true
        Log.w(CAMERA_TAG, "capture timed out")
        pending?.let { finish(it, issue("timeout")) }
    }

    override fun getView(): View = preview.view

    fun capture(side: Boolean, result: MethodChannel.Result) {
        if (disposed || timedOut || !preview.streaming || pending != null) {
            result.success(issue("notReady"))
            return
        }

        pending = result
        handler.postDelayed(captureTimeout, 12_000)
        val callback = object : ImageCapture.OnImageCapturedCallback() {
            override fun onCaptureSuccess(image: ImageProxy) {
                val bitmap = image.use {
                    runCatching { uprightBitmap(it) }.getOrNull()
                }
                main.execute {
                    if (disposed || pending !== result) {
                        bitmap?.recycle()
                        finish(result, issue("timeout"))
                    } else if (bitmap == null) {
                        finish(result, issue("capture"))
                    } else {
                        inspect(bitmap, side, result)
                    }
                }
            }

            override fun onError(exception: ImageCaptureException) {
                Log.w(CAMERA_TAG, "capture error=${exception.imageCaptureError}")
                main.execute { finish(result, issue("capture")) }
            }
        }
        try {
            preview.view.display?.rotation?.let { cameraPhoto.targetRotation = it }
            cameraPhoto.takePicture(worker, callback)
        } catch (_: RuntimeException) {
            Log.w(CAMERA_TAG, "capture could not start")
            finish(result, issue("capture"))
        }
    }

    private fun inspect(bitmap: Bitmap, side: Boolean, result: MethodChannel.Result) {
        val image = InputImage.fromBitmap(bitmap, 0)
        val detection = try {
            faces.value.process(image)
        } catch (error: Exception) {
            detectorFailed(bitmap, result, error)
            return
        }
        detection
            .addOnSuccessListener { found ->
                if (pending !== result || disposed) {
                    bitmap.recycle()
                    finish(result, issue("timeout"))
                    return@addOnSuccessListener
                }
                val face = found.singleOrNull()
                if (face == null) {
                    bitmap.recycle()
                    finish(result, issue(if (found.isEmpty()) "noFace" else "manyFaces"))
                    return@addOnSuccessListener
                }
                worker.execute {
                    val quality = runCatching { photoQuality(bitmap, face, side) }
                        .getOrElse { "capture" }
                    main.execute {
                        when {
                            disposed || pending !== result -> {
                                bitmap.recycle()
                                finish(result, issue("timeout"))
                            }
                            quality != null -> {
                                bitmap.recycle()
                                finish(result, issue(quality))
                            }
                            side -> encode(bitmap, emptyMap(), result)
                            else -> extractContour(image, bitmap, result)
                        }
                    }
                }
            }
            .addOnFailureListener { detectorFailed(bitmap, result, it) }
    }

    private fun extractContour(image: InputImage, bitmap: Bitmap, result: MethodChannel.Result) {
        val detection = try {
            contours.value.process(image)
        } catch (error: Exception) {
            detectorFailed(bitmap, result, error)
            return
        }
        detection
            .addOnSuccessListener { found ->
                val geometry = found.singleOrNull()?.let(::frontGeometry)
                if (disposed || pending !== result || geometry == null) {
                    bitmap.recycle()
                    finish(result, issue("landmarks"))
                } else {
                    encode(bitmap, geometry, result)
                }
            }
            .addOnFailureListener { detectorFailed(bitmap, result, it) }
    }

    private fun detectorFailed(bitmap: Bitmap, result: MethodChannel.Result, error: Exception) {
        Log.w(CAMERA_TAG, "detector failed: ${error.javaClass.simpleName}")
        bitmap.recycle()
        finish(result, issue("analysis"))
    }

    private fun encode(bitmap: Bitmap, geometry: Map<String, Any>, result: MethodChannel.Result) {
        worker.execute {
            val bytes = runCatching {
                val output = ByteArrayOutputStream()
                if (bitmap.compress(Bitmap.CompressFormat.JPEG, 85, output)) {
                    output.toByteArray().takeIf { it.size in 1..MAX_PHOTO_BYTES }
                } else {
                    null
                }
            }.getOrNull()
            bitmap.recycle()
            main.execute {
                finish(result, if (bytes == null) issue("capture") else geometry + ("photo" to bytes))
            }
        }
    }

    private fun finish(result: MethodChannel.Result, data: Map<String, Any>) {
        if (pending !== result) return
        pending = null
        handler.removeCallbacks(captureTimeout)
        result.success(data)
    }

    override fun dispose() {
        if (disposed) return
        disposed = true
        pending?.let { finish(it, issue("capture")) }
        preview.dispose()
        if (faces.isInitialized()) faces.value.close()
        if (contours.isInitialized()) contours.value.close()
        worker.shutdown()
        onDispose()
    }
}

internal const val MAX_PHOTO_BYTES = 1_048_576

internal fun issue(code: String): Map<String, Any> = mapOf("issue" to code)

private fun uprightBitmap(image: ImageProxy): Bitmap? {
    if (image.format != ImageFormat.JPEG) return null
    val buffer = image.planes.single().buffer
    val bytes = ByteArray(buffer.remaining())
    buffer.get(bytes)
    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
    if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
    var sample = 1
    while (maxOf(bounds.outWidth, bounds.outHeight) / sample > 1440) sample *= 2
    val options = BitmapFactory.Options().apply { inSampleSize = sample }
    val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options) ?: return null
    val rotation = image.imageInfo.rotationDegrees
    if (rotation == 0) return bitmap
    return Bitmap.createBitmap(
        bitmap, 0, 0, bitmap.width, bitmap.height,
        Matrix().apply { postRotate(rotation.toFloat()) }, true,
    ).also { if (it !== bitmap) bitmap.recycle() }
}
