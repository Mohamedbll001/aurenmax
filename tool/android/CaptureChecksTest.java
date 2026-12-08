package com.aurenmax.ai.scan;

import java.util.Arrays;
import java.util.Objects;

public final class CaptureChecksTest {
    private static int checks;

    private static void check(boolean valid, String reason) {
        checks++;
        if (!valid) throw new AssertionError(reason);
    }

    private static double[] uniform(double value) {
        double[] grid = new double[CaptureChecks.GRID * CaptureChecks.GRID];
        Arrays.fill(grid, value);
        return grid;
    }

    private static void issue(String expected, double[] grid) {
        check(Objects.equals(expected, CaptureChecks.lightAndFocus(grid)), "Expected " + expected);
    }

    public static void main(String[] args) {
        issue("dark", uniform(25));
        issue("bright", uniform(245));
        issue("blur", uniform(120));
        issue("capture", uniform(Double.NaN));
        issue("capture", new double[0]);
        double[] clipped = uniform(205);
        Arrays.fill(clipped, 0, 500, 255);
        issue("bright", clipped);
        double[] shadows = uniform(150);
        Arrays.fill(shadows, 0, 500, 0);
        issue("dark", shadows);
        double[] detail = uniform(100);
        for (int i = 0; i < detail.length; i += 2) detail[i] = 140;
        issue(null, detail);
        check(CaptureChecks.supportedFaceSize(200, 200, false), "front contour pixel support");
        check(!CaptureChecks.supportedFaceSize(225, 199, false), "short face contour");
        check(CaptureChecks.supportedPose(0, 11, 12, false), "front pose boundary");
        check(!CaptureChecks.supportedPose(0, 12, 0, false), "front yaw rejected");
        check(!CaptureChecks.supportedPose(15, 0, 0, false), "front pitch rejected");
        check(CaptureChecks.supportedPose(0, -28, 0, true), "side yaw boundary");
        check(!CaptureChecks.supportedPose(0, 0, 0, true), "front cannot pass for a side shot");
        check(!CaptureChecks.supportedPose(Float.NaN, 10, 0, false), "missing pose fails closed");
        System.out.println(checks + " Android capture assertions passed");
    }
}
