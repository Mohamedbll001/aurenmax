package com.aurenmax.ai.scan

import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.PointF
import com.google.mlkit.vision.face.Face
import com.google.mlkit.vision.face.FaceContour
import com.google.mlkit.vision.face.FaceLandmark
import kotlin.math.abs

internal fun photoQuality(image: Bitmap, face: Face, side: Boolean): String? {
    val box = face.boundingBox
    val widthRatio = box.width().toDouble() / image.width
    val heightRatio = box.height().toDouble() / image.height
    if (!CaptureChecks.supportedFaceSize(box.width(), box.height(), side)) return "far"
    if (widthRatio < (if (side) 0.19 else 0.30) || heightRatio < 0.36) return "far"
    if (widthRatio > 0.76 || heightRatio > 0.80) return "near"
    if (box.left < image.width * .04 || box.right > image.width * .96 ||
        box.top < image.height * .04 || box.bottom > image.height * .96 ||
        abs(box.exactCenterX() / image.width - .5) > .21 ||
        abs(box.exactCenterY() / image.height - .5) > .21
    ) return "center"

    if (!supportedPose(face, side)) return "pose"

    // Sample the middle of the face box on a fixed grid so focus checks use
    // roughly the same spatial scale and do not depend on the background.
    val count = CaptureChecks.GRID
    val light = DoubleArray(count * count)
    for (j in 0 until count) {
        for (i in 0 until count) {
            val x = box.left + ((.15 + .70 * i / (count - 1)) * box.width()).toInt()
            val y = box.top + ((.15 + .70 * j / (count - 1)) * box.height()).toInt()
            val color = image.getPixel(x, y)
            light[j * count + i] =
                .2126 * Color.red(color) + .7152 * Color.green(color) + .0722 * Color.blue(color)
        }
    }
    return CaptureChecks.lightAndFocus(light)
}

private fun supportedPose(face: Face, side: Boolean) =
    CaptureChecks.supportedPose(
        face.headEulerAngleX, face.headEulerAngleY, face.headEulerAngleZ, side,
    )

internal fun frontGeometry(face: Face): Map<String, Any>? {
    if (!supportedPose(face, side = false)) return null
    val outline = face.getContour(FaceContour.FACE)?.points ?: return null
    val eyes = listOfNotNull(
        face.getLandmark(FaceLandmark.LEFT_EYE)?.position,
        face.getLandmark(FaceLandmark.RIGHT_EYE)?.position,
    )
    if (outline.size != 36 || eyes.size != 2) return null
    fun PointF.pair() = listOf(x.toDouble(), y.toDouble())
    val geometry = mutableMapOf<String, Any>(
        "outline" to outline.map { it.pair() },
        "eyes" to eyes.map { it.pair() },
    )
    val leftBrow = face.getContour(FaceContour.LEFT_EYEBROW_BOTTOM)?.points.orEmpty()
    val rightBrow = face.getContour(FaceContour.RIGHT_EYEBROW_BOTTOM)?.points.orEmpty()
    if (leftBrow.isNotEmpty() && rightBrow.isNotEmpty()) {
        geometry["browLine"] = listOf(
            (leftBrow.map { it.x }.average() + rightBrow.map { it.x }.average()) / 2,
            (leftBrow.map { it.y }.average() + rightBrow.map { it.y }.average()) / 2,
        )
    }
    face.getLandmark(FaceLandmark.NOSE_BASE)?.position?.let {
        geometry["noseBase"] = it.pair()
    }
    return geometry
}
