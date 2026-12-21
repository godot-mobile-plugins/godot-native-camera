//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera.model;

import org.godotengine.godot.Dictionary;


public class FeedRequest {
	private static final String CLASS_NAME = FeedRequest.class.getSimpleName();
	private static final String LOG_TAG = "godot::" + CLASS_NAME;

	private static final String DATA_CAMERA_ID_PROPERTY = "camera_id";
	private static final String DATA_WIDTH_PROPERTY = "width";
	private static final String DATA_HEIGHT_PROPERTY = "height";
	private static final String DATA_FRAMES_TO_SKIP_PROPERTY = "frames_to_skip";
	private static final String DATA_ROTATION_PROPERTY = "rotation";
	private static final String DATA_OUTPUT_FORMAT_PROPERTY = "output_format";
	private static final String DATA_MIRROR_HORIZONTAL_PROPERTY = "mirror_horizontal";
	private static final String DATA_MIRROR_VERTICAL_PROPERTY = "mirror_vertical";
	private static final String DATA_SCALE_WIDTH_PROPERTY = "scale_width";
	private static final String DATA_SCALE_HEIGHT_PROPERTY = "scale_height";
	private static final String DATA_AUTO_UPRIGHT_PROPERTY = "auto_upright";

	private Dictionary data;


	public FeedRequest(Dictionary data) {
		this.data = data;
	}


	public String getCameraId() {
		return data.containsKey(DATA_CAMERA_ID_PROPERTY) ? (String) data.get(DATA_CAMERA_ID_PROPERTY) : "";
	}


	public int getWidth() {
		return data.containsKey(DATA_WIDTH_PROPERTY) ? toInt(data.get(DATA_WIDTH_PROPERTY)) : -1;
	}


	public int getHeight() {
		return data.containsKey(DATA_HEIGHT_PROPERTY) ? toInt(data.get(DATA_HEIGHT_PROPERTY)) : -1;
	}


	public int getFramesToSkip() {
		return data.containsKey(DATA_FRAMES_TO_SKIP_PROPERTY) ? toInt(data.get(DATA_FRAMES_TO_SKIP_PROPERTY)) : 1;
	}


	public int getRotation() {
		return data.containsKey(DATA_ROTATION_PROPERTY) ? toInt(data.get(DATA_ROTATION_PROPERTY)) : 0;
	}


	/**
	 * Returns the pixel format of the emitted frames. Defaults to {@link OutputFormat#RGBA} when
	 * the value is missing or unknown.
	 */
	public OutputFormat getOutputFormat() {
		return data.containsKey(DATA_OUTPUT_FORMAT_PROPERTY)
				? OutputFormat.fromValue(toInt(data.get(DATA_OUTPUT_FORMAT_PROPERTY)))
				: OutputFormat.RGBA;
	}


	public boolean isMirrorHorizontal() {
		return data.containsKey(DATA_MIRROR_HORIZONTAL_PROPERTY) ?
				(boolean) data.get(DATA_MIRROR_HORIZONTAL_PROPERTY) : false;
	}


	public boolean isMirrorVertical() {
		return data.containsKey(DATA_MIRROR_VERTICAL_PROPERTY) ?
				(boolean) data.get(DATA_MIRROR_VERTICAL_PROPERTY) : false;
	}


	/**
	 * Returns the target width (pixels) to scale the post-processed frame to.
	 * A value of 0 (the default) means no scaling on this axis.
	 * Scaling is only applied when both scale_width and scale_height are non-zero.
	 */
	public int getScaleWidth() {
		return data.containsKey(DATA_SCALE_WIDTH_PROPERTY) ? toInt(data.get(DATA_SCALE_WIDTH_PROPERTY)) : 0;
	}


	/**
	 * Returns the target height (pixels) to scale the post-processed frame to.
	 * A value of 0 (the default) means no scaling on this axis.
	 * Scaling is only applied when both scale_width and scale_height are non-zero.
	 */
	public int getScaleHeight() {
		return data.containsKey(DATA_SCALE_HEIGHT_PROPERTY) ? toInt(data.get(DATA_SCALE_HEIGHT_PROPERTY)) : 0;
	}


	/**
	 * When true the plugin will automatically compute the rotation needed to
	 * produce an upright image, taking into account both the camera sensor
	 * orientation and the current device orientation.  The manual {@code rotation}
	 * field is ignored while this flag is active.
	 */
	public boolean isAutoUpright() {
		return data.containsKey(DATA_AUTO_UPRIGHT_PROPERTY) ?
				(boolean) data.get(DATA_AUTO_UPRIGHT_PROPERTY) : false;
	}


	public Dictionary getRawData() {
		return data;
	}


	private int toInt(Object godotInt) {
		return ((Long) godotInt).intValue();
	}
}
