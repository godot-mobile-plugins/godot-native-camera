//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera.model;

import android.annotation.SuppressLint;
import android.hardware.camera2.CameraCharacteristics;
import android.os.Build;
import android.util.Range;


/**
 * Zoom range supported by a camera, and the math to apply a zoom factor to it.
 *
 * <p>On API 30+ cameras report {@link CameraCharacteristics#CONTROL_ZOOM_RATIO_RANGE}, and zoom is
 * applied with {@code CaptureRequest.CONTROL_ZOOM_RATIO}. The minimum may be below 1.0 on
 * logical multi-camera devices with an ultra-wide lens. On older versions, and on cameras that
 * don't report a ratio range, the range is 1.0 to
 * {@link CameraCharacteristics#SCALER_AVAILABLE_MAX_DIGITAL_ZOOM}, and zoom is applied by cropping
 * the sensor's active array with {@code CaptureRequest.SCALER_CROP_REGION}.
 */
public class ZoomRange {
	public static final float DEFAULT_ZOOM = 1.0f;

	private final float minZoom;
	private final float maxZoom;
	private final boolean usesZoomRatio;

	public ZoomRange(float minZoom, float maxZoom, boolean usesZoomRatio) {
		this.minZoom = minZoom;
		this.maxZoom = Math.max(minZoom, maxZoom);
		this.usesZoomRatio = usesZoomRatio;
	}

	/**
	 * Reads the zoom range of a camera.
	 *
	 * @param characteristics the camera's characteristics
	 * @param sdkInt the Android API level, normally {@link Build.VERSION#SDK_INT}; a parameter so
	 *     that unit tests can cover both paths
	 */
	// Lint can't see that sdkInt guards the API 30 field, so NewApi is suppressed here
	@SuppressLint("NewApi")
	public static ZoomRange fromCharacteristics(CameraCharacteristics characteristics, int sdkInt) {
		if (sdkInt >= Build.VERSION_CODES.R) {
			Range<Float> ratioRange = characteristics.get(CameraCharacteristics.CONTROL_ZOOM_RATIO_RANGE);
			if (ratioRange != null && ratioRange.getLower() != null && ratioRange.getUpper() != null) {
				return new ZoomRange(ratioRange.getLower(), ratioRange.getUpper(), true);
			}
		}

		Float maxDigitalZoom = characteristics.get(CameraCharacteristics.SCALER_AVAILABLE_MAX_DIGITAL_ZOOM);
		float max = (maxDigitalZoom != null && maxDigitalZoom > DEFAULT_ZOOM) ? maxDigitalZoom : DEFAULT_ZOOM;
		return new ZoomRange(DEFAULT_ZOOM, max, false);
	}

	public float getMinZoom() {
		return minZoom;
	}

	public float getMaxZoom() {
		return maxZoom;
	}

	/**
	 * Whether zoom is applied with {@code CONTROL_ZOOM_RATIO} (API 30+) rather than a crop region.
	 */
	public boolean usesZoomRatio() {
		return usesZoomRatio;
	}

	/**
	 * Clamps a requested zoom factor to this range. NaN is treated as the default zoom.
	 */
	public float clamp(float factor) {
		if (Float.isNaN(factor)) {
			factor = DEFAULT_ZOOM;
		}
		return Math.min(maxZoom, Math.max(minZoom, factor));
	}

	/**
	 * Computes the centered crop region that applies {@code zoom} to a sensor active array of
	 * {@code activeWidth × activeHeight}, in active-array coordinates.
	 *
	 * @return {@code {left, top, right, bottom}}
	 */
	public static int[] computeCropRegion(int activeWidth, int activeHeight, float zoom) {
		float safeZoom = (zoom > DEFAULT_ZOOM) ? zoom : DEFAULT_ZOOM;
		int cropWidth = Math.max(1, Math.round(activeWidth / safeZoom));
		int cropHeight = Math.max(1, Math.round(activeHeight / safeZoom));
		int left = (activeWidth - cropWidth) / 2;
		int top = (activeHeight - cropHeight) / 2;
		return new int[] { left, top, left + cropWidth, top + cropHeight };
	}
}
