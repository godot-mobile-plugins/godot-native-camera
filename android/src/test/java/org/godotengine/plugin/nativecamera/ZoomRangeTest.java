//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera.model;

import android.hardware.camera2.CameraCharacteristics;
import android.os.Build;
import android.util.Range;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

/**
 * Unit tests for {@link ZoomRange}.
 *
 * <p>The API level is passed to {@link ZoomRange#fromCharacteristics} explicitly, so both the
 * API 30+ zoom ratio path and the older crop-region path are covered. As in
 * {@link CameraInfoTest}, characteristic keys are null in local unit tests, so
 * {@link CameraCharacteristics#get} is stubbed by call order: the zoom ratio range first (API 30+
 * only), then the maximum digital zoom.
 */
@ExtendWith(MockitoExtension.class)
public class ZoomRangeTest {

	private static final float DELTA = 0.0001f;

	@SuppressWarnings("unchecked")
	private static Range<Float> range(float lower, float upper) {
		Range<Float> range = mock(Range.class);
		when(range.getLower()).thenReturn(lower);
		when(range.getUpper()).thenReturn(upper);
		return range;
	}

	@SuppressWarnings("unchecked")
	private static CameraCharacteristics characteristics(Object first, Object... rest) {
		CameraCharacteristics chars = mock(CameraCharacteristics.class);
		when(chars.get(any())).thenReturn(first, rest);
		return chars;
	}

	// -- fromCharacteristics: API 30+ ---------------------------------------

	@Test
	public void fromCharacteristics_api30_usesZoomRatioRange() {
		ZoomRange zoom = ZoomRange.fromCharacteristics(characteristics(range(0.5f, 10.0f)), Build.VERSION_CODES.R);
		assertEquals(0.5f, zoom.getMinZoom(), DELTA);
		assertEquals(10.0f, zoom.getMaxZoom(), DELTA);
		assertTrue(zoom.usesZoomRatio());
	}

	@Test
	public void fromCharacteristics_api30_withoutRatioRange_fallsBackToMaxDigitalZoom() {
		ZoomRange zoom = ZoomRange.fromCharacteristics(characteristics(null, 4.0f), Build.VERSION_CODES.R);
		assertEquals(1.0f, zoom.getMinZoom(), DELTA);
		assertEquals(4.0f, zoom.getMaxZoom(), DELTA);
		assertFalse(zoom.usesZoomRatio());
	}

	// -- fromCharacteristics: before API 30 ---------------------------------

	@Test
	public void fromCharacteristics_api29_usesMaxDigitalZoom() {
		ZoomRange zoom = ZoomRange.fromCharacteristics(characteristics(6.0f), Build.VERSION_CODES.Q);
		assertEquals(1.0f, zoom.getMinZoom(), DELTA);
		assertEquals(6.0f, zoom.getMaxZoom(), DELTA);
		assertFalse(zoom.usesZoomRatio());
	}

	@Test
	public void fromCharacteristics_nullMaxDigitalZoom_isNoZoom() {
		ZoomRange zoom = ZoomRange.fromCharacteristics(characteristics(null), Build.VERSION_CODES.Q);
		assertEquals(1.0f, zoom.getMinZoom(), DELTA);
		assertEquals(1.0f, zoom.getMaxZoom(), DELTA);
	}

	@Test
	public void fromCharacteristics_maxDigitalZoomBelowOne_isNoZoom() {
		ZoomRange zoom = ZoomRange.fromCharacteristics(characteristics(0.5f), Build.VERSION_CODES.Q);
		assertEquals(1.0f, zoom.getMaxZoom(), DELTA);
	}

	// -- constructor and clamp ----------------------------------------------

	@Test
	public void constructor_maxBelowMin_isRaisedToMin() {
		ZoomRange zoom = new ZoomRange(2.0f, 1.0f, false);
		assertEquals(2.0f, zoom.getMaxZoom(), DELTA);
	}

	@Test
	public void clamp_withinRange_isUnchanged() {
		assertEquals(2.5f, new ZoomRange(1.0f, 10.0f, true).clamp(2.5f), DELTA);
	}

	@Test
	public void clamp_belowMinimum_returnsMinimum() {
		assertEquals(1.0f, new ZoomRange(1.0f, 10.0f, true).clamp(0.2f), DELTA);
	}

	@Test
	public void clamp_aboveMaximum_returnsMaximum() {
		assertEquals(10.0f, new ZoomRange(1.0f, 10.0f, true).clamp(25.0f), DELTA);
	}

	@Test
	public void clamp_minimumBelowOne_allowsWideAngle() {
		assertEquals(0.6f, new ZoomRange(0.6f, 8.0f, true).clamp(0.6f), DELTA);
	}

	@Test
	public void clamp_nan_returnsDefaultZoom() {
		assertEquals(1.0f, new ZoomRange(1.0f, 10.0f, true).clamp(Float.NaN), DELTA);
	}

	// -- computeCropRegion ----------------------------------------------------

	@Test
	public void computeCropRegion_zoom2_isCenteredHalf() {
		assertArrayEquals(new int[] { 1000, 750, 3000, 2250 }, ZoomRange.computeCropRegion(4000, 3000, 2.0f));
	}

	@Test
	public void computeCropRegion_zoom1_isFullActiveArray() {
		assertArrayEquals(new int[] { 0, 0, 4000, 3000 }, ZoomRange.computeCropRegion(4000, 3000, 1.0f));
	}

	@Test
	public void computeCropRegion_zoomBelowOne_isFullActiveArray() {
		assertArrayEquals(new int[] { 0, 0, 4000, 3000 }, ZoomRange.computeCropRegion(4000, 3000, 0.5f));
	}

	@Test
	public void computeCropRegion_keepsAspectRatio() {
		int[] crop = ZoomRange.computeCropRegion(4032, 3024, 3.0f);
		assertEquals(1344, crop[2] - crop[0]);
		assertEquals(1008, crop[3] - crop[1]);
	}

	@Test
	public void computeCropRegion_hugeZoom_keepsAtLeastOnePixel() {
		int[] crop = ZoomRange.computeCropRegion(100, 100, 10000.0f);
		assertEquals(1, crop[2] - crop[0]);
		assertEquals(1, crop[3] - crop[1]);
	}
}
