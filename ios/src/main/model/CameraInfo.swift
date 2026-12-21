//
// © 2026-present https://github.com/cengiz-pz
//

import AVFoundation
import Foundation

@objc public final class CameraInfo: NSObject {
	@objc let id: String
	@objc let device: AVCaptureDevice
	@objc let outputSizes: [FrameSize]

	/// The clockwise angle in degrees (0, 90, 180, or 270) that the camera
	/// sensor image must be rotated to be upright when the device is held in
	/// its natural (portrait) orientation.
	///
	/// On iPhone, all built-in cameras capture natively in landscape, so this
	/// value is 90°.  On some iPad models the camera may be mounted differently
	/// and return 0°.  The value is a fixed hardware property and does not
	/// change with device rotation.  It is used alongside `isFrontFacing` to
	/// implement custom frame-processing pipelines that must account for sensor
	/// mounting angle independently of live device orientation.
	@objc let sensorOrientation: Int

	/// The smallest zoom factor the camera supports (`minAvailableVideoZoomFactor`).
	@objc let minZoom: Double

	/// The largest zoom factor the camera supports (`maxAvailableVideoZoomFactor`).
	@objc let maxZoom: Double

	/// Whether the camera has a torch that can be used as a flashlight (`hasTorch`).
	@objc let hasFlash: Bool

	@objc(initWithId:device:outputSizes:sensorOrientation:minZoom:maxZoom:hasFlash:)
	init(id cameraId: String, device: AVCaptureDevice, outputSizes: [FrameSize], sensorOrientation: Int,
			minZoom: Double, maxZoom: Double, hasFlash: Bool) {
		self.id = cameraId
		self.device = device
		self.outputSizes = outputSizes
		self.sensorOrientation = sensorOrientation
		self.minZoom = minZoom
		self.maxZoom = max(minZoom, maxZoom)
		self.hasFlash = hasFlash
		super.init()
	}

	/// Creates a camera info without a flash.
	@objc(initWithId:device:outputSizes:sensorOrientation:minZoom:maxZoom:)
	convenience init(id cameraId: String, device: AVCaptureDevice, outputSizes: [FrameSize],
			sensorOrientation: Int, minZoom: Double, maxZoom: Double) {
		self.init(id: cameraId, device: device, outputSizes: outputSizes, sensorOrientation: sensorOrientation,
				minZoom: minZoom, maxZoom: maxZoom, hasFlash: false)
	}

	/// Creates a camera info with a zoom range of 1.0 (no zoom) and without a flash.
	@objc(initWithId:device:outputSizes:sensorOrientation:)
	convenience init(id cameraId: String, device: AVCaptureDevice, outputSizes: [FrameSize],
			sensorOrientation: Int) {
		self.init(id: cameraId, device: device, outputSizes: outputSizes, sensorOrientation: sensorOrientation,
				minZoom: 1.0, maxZoom: 1.0, hasFlash: false)
	}
}
