package com.aurenmax.ai.scan;

/** Deterministic checks on one captured frame. Lighting thresholds are heuristics. */
final class CaptureChecks {
    static final int GRID = 32;

    private CaptureChecks() {}

    static boolean supportedFaceSize(int width, int height, boolean side) {
        // ML Kit recommends at least 200 by 200 pixels for face contours.
        return side ? width >= 100 : width >= 200 && height >= 200;
    }

    static boolean supportedPose(float pitch, float yaw, float roll, boolean side) {
        if (!Float.isFinite(pitch) || !Float.isFinite(yaw) || !Float.isFinite(roll)) return false;
        float turn = Math.abs(yaw);
        return Math.abs(pitch) <= 14 && Math.abs(roll) <= 12
            && (side ? turn >= 28 && turn <= 55 : turn <= 11);
    }

    static String lightAndFocus(double[] light) {
        if (light.length != GRID * GRID) return "capture";
        double sum = 0;
        int shadows = 0;
        int highlights = 0;
        for (double value : light) {
            if (!Double.isFinite(value) || value < 0 || value > 255) return "capture";
            sum += value;
            if (value < 18) shadows++;
            if (value > 246) highlights++;
        }
        double mean = sum / light.length;
        if (mean < 42 || shadows > light.length * .42) return "dark";
        if (mean > 225 || highlights > light.length * .35) return "bright";
        double edges = 0;
        for (int y = 1; y < GRID - 1; y++) {
            for (int x = 1; x < GRID - 1; x++) {
                int p = y * GRID + x;
                double laplacian = 4 * light[p]
                    - light[p - 1] - light[p + 1] - light[p - GRID] - light[p + GRID];
                edges += laplacian * laplacian;
            }
        }
        return edges / ((GRID - 2) * (GRID - 2)) < 85 ? "blur" : null;
    }
}
