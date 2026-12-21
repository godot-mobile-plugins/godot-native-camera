//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera.model;


/**
 * Pixel format of the emitted frames. The values match {@code FeedRequest.OutputFormat} in
 * GDScript.
 */
public enum OutputFormat {
	/** 4 bytes per pixel: red, green, blue, alpha. */
	RGBA(0),

	/** 1 byte per pixel: the Y (luma) plane of the camera's YUV image. */
	GRAYSCALE(1),

	/**
	 * YUV 4:2:0 in NV12 layout: the full-resolution Y plane, followed by a plane of
	 * {@code ceil(width / 2) × ceil(height / 2)} interleaved U and V byte pairs.
	 */
	YUV_RAW(2);

	private final int value;

	OutputFormat(int value) {
		this.value = value;
	}

	public int getValue() {
		return value;
	}

	/**
	 * Returns the format with the given value, or {@link #RGBA} for an unknown value.
	 */
	public static OutputFormat fromValue(int value) {
		for (OutputFormat format : values()) {
			if (format.value == value) {
				return format;
			}
		}
		return RGBA;
	}

	/**
	 * Returns the size in bytes of a frame of {@code width × height} pixels in this format.
	 */
	public int frameSize(int width, int height) {
		switch (this) {
			case GRAYSCALE:
				return width * height;
			case YUV_RAW:
				return width * height + uvPlaneWidth(width) * uvPlaneHeight(height) * 2;
			default:
				return width * height * 4;
		}
	}

	/** Width of the UV plane of an NV12 frame, in U/V pairs. */
	public static int uvPlaneWidth(int width) {
		return (width + 1) / 2;
	}

	/** Height of the UV plane of an NV12 frame, in rows. */
	public static int uvPlaneHeight(int height) {
		return (height + 1) / 2;
	}
}
