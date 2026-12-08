package com.aurenmax.ai.scan

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageFormat
import android.graphics.Matrix
import android.os.Handler
import android.os.Looper
import android.util.Size
import android.view.View
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat
import com.aurenmax.ai.MainActivity
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetectorOptions
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/** JPEG pixels and estimates stay in memory until the user chooses to save. */
internal class FaceCaptureView(
    activity: MainActivity,
    private val onDispose: () -> Unit,
) : PlatformView {
    private val previewView = PreviewView(activity).apply {
        implementationMode = PreviewView.ImplementationMode.COMPATIBLE
        scaleType = PreviewView.ScaleType.FIT_CENTER
    }
    private val preview = Preview.Builder().build()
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
    // Contour mode can return only the dominant face. Count faces first
    // without requesting landmarks that the quality gate does not use.
    private val faces = FaceDetection.getClient(
        FaceDetectorOptions.Builder()
            .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_ACCURATE)
            .build(),
    )
    private val contours = FaceDetection.getClient(
        FaceDetectorOptions.Builder()
            .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_ACCURATE)
            .setLandmarkMode(FaceDetectorOptions.LANDMARK_MODE_ALL)
            .setContourMode(FaceDetectorOptions.CONTOUR_MODE_ALL)
            .build(),
    )
    private val main = ContextCompat.getMainExecutor(activity)
    private val worker = Executors.newSingleThreadExecutor()
    private val handler = Handler(Looper.getMainLooper())
    private var camera: ProcessCameraProvider? = null
    private var pending: MethodChannel.Result? = null
    private var inFlight = false
    private var disposed = false
    private var unsupported = false
    private val captureTimeout = Runnable {
        val result = pending
        pending = null
        result?.success(issue("timeout"))
    }

    init {
        val provider = ProcessCameraProvider.getInstance(activity)
        provider.addListener({
            if (disposed) return@addListener
            try {
                val cameras = provider.get()
                if (!cameras.hasCamera(CameraSelector.DEFAULT_FRONT_CAMERA)) {
                    unsupported = true
                    return@addListener
                }
                preview.setSurfaceProvider(previewView.surfaceProvider)
                cameras.bindToLifecycle(
                    activity, CameraSelector.DEFAULT_FRONT_CAMERA, preview, cameraPhoto,
                )
                camera = cameras
            } catch (_: Exception) {
                unsupported = true
            }
        }, main)
    }

    override fun getView(): View = previewView

    fun capture(side: Boolean, result: MethodChannel.Result) {
        if (unsupported || disposed) {
            result.success(issue("unsupported"))
            return
        }
        if (camera == null || inFlight) {
            result.success(issue("notReady"))
            return
        }

        inFlight = true
        pending = result
        handler.postDelayed(captureTimeout, 12_000)
        previewView.display?.rotation?.let { cameraPhoto.targetRotation = it }
        cameraPhoto.takePicture(worker, object : ImageCapture.OnImageCapturedCallback() {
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
                main.execute { finish(result, issue("capture")) }
            }
        })
    }

    private fun inspect(bitmap: Bitmap, side: Boolean, result: MethodChannel.Result) {
        val image = InputImage.fromBitmap(bitmap, 0)
        faces.process(image)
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
            .addOnFailureListener {
                bitmap.recycle()
                finish(result, issue("capture"))
            }
    }

    private fun extractContour(image: InputImage, bitmap: Bitmap, result: MethodChannel.Result) {
        contours.process(image)
            .addOnSuccessListener { found ->
                val geometry = found.singleOrNull()?.let(::frontGeometry)
                if (disposed || pending !== result || geometry == null) {
                    bitmap.recycle()
                    finish(result, issue("landmarks"))
                } else {
                    encode(bitmap, geometry, result)
                }
            }
            .addOnFailureListener {
                bitmap.recycle()
                finish(result, issue("landmarks"))
            }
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
        inFlight = false
        if (pending !== result) return
        pending = null
        handler.removeCallbacks(captureTimeout)
        result.success(data)
    }

    override fun dispose() {
        if (disposed) return
        disposed = true
        pending?.let { finish(it, issue("capture")) }
        camera?.unbind(preview, cameraPhoto)
        faces.close()
        contours.close()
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
