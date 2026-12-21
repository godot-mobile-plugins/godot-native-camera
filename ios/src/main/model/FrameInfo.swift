//
// © 2026-present https://github.com/cengiz-pz
//

import Foundation

/// Pixel format of the emitted frames. The values match `FeedRequest.OutputFormat` in GDScript.
@objc public enum OutputFormat: Int {
	/// 4 bytes per pixel: red, green, blue, alpha.
	case rgba = 0
	/// 1 byte per pixel: the luma (Y) plane.
	case grayscale = 1
	/// YUV 4:2:0 in NV12 layout: the full-resolution Y plane, followed by a plane of
	/// `ceil(width / 2) × ceil(height / 2)` interleaved U and V byte pairs.
	case yuvRaw = 2

	/// Returns the format with the given value, or `.rgba` for an unknown value.
	static func from(_ value: Int) -> OutputFormat {
		return OutputFormat(rawValue: value) ?? .rgba
	}

	/// Width of the UV plane of an NV12 frame, in U/V pairs.
	static func uvPlaneWidth(_ width: Int) -> Int {
		return (width + 1) / 2
	}

	/// Height of the UV plane of an NV12 frame, in rows.
	static func uvPlaneHeight(_ height: Int) -> Int {
		return (height + 1) / 2
	}
}

@objc public final class FrameInfo: NSObject {
	@objc let buffer: Data
	@objc let width: Int
	@objc let height: Int
	@objc let rotation: Int
	@objc let outputFormat: OutputFormat

	@objc(initWithBuffer:width:height:rotation:outputFormat:)
	init(buffer: Data, width: Int, height: Int, rotation: Int, outputFormat: OutputFormat) {
		self.buffer = buffer
		self.width = width
		self.height = height
		self.rotation = rotation
		self.outputFormat = outputFormat
		super.init()
	}
}
