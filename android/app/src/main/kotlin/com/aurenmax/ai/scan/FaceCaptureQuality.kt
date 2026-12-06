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
    if (box.width() < (if (side) 100 else 200)) return "far"
    if (widthRatio < (if (side) 0.19 else 0.30) || heightRatio < 0.36) return "far"
    if (widthRatio > 0.76 || heightRatio > 0.80) return "near"
    if (box.left < image.width * .04 || box.right > image.width * .96 ||
        box.top < image.height * .04 || box.bottom > image.height * .96 ||
        abs(box.exactCenterX() / image.width - .5) > .21 ||
        abs(box.exactCenterY() / image.height - .5) > .21
    ) return "center"

    val yaw = abs(face.headEulerAngleY)
    if (abs(face.headEulerAngleX) > 14 || abs(face.headEulerAngleZ) > 12 ||
        (if (side) yaw !in 28f..55f else yaw > 11)
    ) return "pose"

    // Sample the middle of the face box on a fixed grid so focus checks use
    // roughly the same spatial scale and do not depend on the background.
    val count = 32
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
    val mean = light.average()
    if (mean < 42 || light.count { it < 18 } > light.size * .42) return "dark"
    if (mean > 225 || light.count { it > 246 } > light.size * .35) return "bright"
    var edges = 0.0
    for (j in 1 until count - 1) {
        for (i in 1 until count - 1) {
            val p = j * count + i
            val laplacian = 4 * light[p] -
                light[p - 1] - light[p + 1] - light[p - count] - light[p + count]
            edges += laplacian * laplacian
        }
    }
    if (edges / ((count - 2) * (count - 2)) < 85) return "blur"
    return null
}

internal fun frontGeometry(face: Face): Map<String, Any>? {
    val outline = face.getContour(FaceContour.FACE)?.points ?: return null
    val eyes = listOfNotNull(
        face.getLandmark(FaceLandmark.LEFT_EYE)?.position,
        face.getLandmark(FaceLandmark.RIGHT_EYE)?.position,
    )
    if (outline.size != 36 || eyes.size != 2) return null
    fun PointF.pair() = listOf(x.toDouble(), y.toDouble())
    return mapOf("outline" to outline.map { it.pair() }, "eyes" to eyes.map { it.pair() })
}
