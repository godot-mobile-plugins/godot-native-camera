//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera.model;

import android.util.Size;

import android.graphics.ImageFormat;
import android.hardware.camera2.CameraCharacteristics;
import android.os.Build;

import java.util.ArrayList;
import java.util.List;

import org.godotengine.godot.Dictionary;


public class CameraInfo {
	private static final String CLASS_NAME = CameraInfo.class.getSimpleName();
	private static final String LOG_TAG = "godot::" + CLASS_NAME;

	private static final String DATA_CAMERA_ID_PROPERTY = "camera_id";
	private static final String DATA_IS_FRONT_FACING_PROPERTY = "is_front_facing";
	private static final String DATA_OUTPUT_SIZES_PROPERTY = "output_sizes";
	private static final String DATA_SENSOR_ORIENTATION_PROPERTY = "sensor_orientation";
	private static final String DATA_MIN_ZOOM_PROPERTY = "min_zoom";
	private static final String DATA_MAX_ZOOM_PROPERTY = "max_zoom";
	private static final String DATA_HAS_FLASH_PROPERTY = "has_flash";

	private String cameraId;
	private CameraCharacteristics characteristics;

	public CameraInfo(String cameraId, CameraCharacteristics characteristics) {
		this.cameraId = cameraId;
		this.characteristics = characteristics;
	}

	public Dictionary buildRawData() {
		Dictionary dict = new Dictionary();

		dict.put(DATA_CAMERA_ID_PROPERTY, cameraId);

		Integer facing = characteristics.get(CameraCharacteristics.LENS_FACING);
		dict.put(DATA_IS_FRONT_FACING_PROPERTY,
				facing != null && facing == CameraCharacteristics.LENS_FACING_FRONT);

		android.hardware.camera2.params.StreamConfigurationMap map =
				characteristics.get(CameraCharacteristics.SCALER_STREAM_CONFIGURATION_MAP);

		List<Dictionary> dictList = new ArrayList<>();

		if (map != null) {
			Size[] sizes = map.getOutputSizes(ImageFormat.YUV_420_888);
			if (sizes != null) {
				for (Size size : sizes) {
					dictList.add(new FrameSize(size).buildRawData());
				}
			}
		}

		dict.put(DATA_OUTPUT_SIZES_PROPERTY, dictList.toArray());

		// SENSOR_ORIENTATION is the clockwise angle (0, 90, 180, or 270 degrees) that
		// the camera image must be rotated to be upright when the device is held in its
		// natural (portrait) orientation.  Null-safe: defaults to 0 when the value is
		// unavailable (e.g. on emulators or in unit tests).
		Integer sensorOrientation = characteristics.get(CameraCharacteristics.SENSOR_ORIENTATION);
		dict.put(DATA_SENSOR_ORIENTATION_PROPERTY, sensorOrientation != null ? sensorOrientation : 0);

		// Zoom factors are sent as doubles, which Godot receives as floats.
		ZoomRange zoomRange = ZoomRange.fromCharacteristics(characteristics, Build.VERSION.SDK_INT);
		dict.put(DATA_MIN_ZOOM_PROPERTY, (double) zoomRange.getMinZoom());
		dict.put(DATA_MAX_ZOOM_PROPERTY, (double) zoomRange.getMaxZoom());

		Boolean flashAvailable = characteristics.get(CameraCharacteristics.FLASH_INFO_AVAILABLE);
		dict.put(DATA_HAS_FLASH_PROPERTY, Boolean.TRUE.equals(flashAvailable));

		return dict;
	}
}
