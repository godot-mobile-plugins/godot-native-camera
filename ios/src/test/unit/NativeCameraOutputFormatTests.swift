//
// © 2026-present https://github.com/cengiz-pz
//

import CoreVideo
@testable import native_camera_plugin
import XCTest
// MARK: - Output Format Tests

/// Tests the output format enum and the helpers that read captured planes for each format.
final class NativeCameraOutputFormatTests: XCTestCase {

	private var camera: NativeCamera!

	override func setUp() {
		super.setUp()
		camera = NativeCamera()
	}

	override func tearDown() {
		camera = nil
		super.tearDown()
	}

	func test_outputFormat_valuesMatchGdscriptEnum() {
		XCTAssertEqual(OutputFormat.rgba.rawValue, 0)
		XCTAssertEqual(OutputFormat.grayscale.rawValue, 1)
		XCTAssertEqual(OutputFormat.yuvRaw.rawValue, 2)
	}

	func test_outputFormat_from_unknownDefaultsToRgba() {
		XCTAssertEqual(OutputFormat.from(-1), .rgba)
		XCTAssertEqual(OutputFormat.from(3), .rgba)
		XCTAssertEqual(OutputFormat.from(2), .yuvRaw)
	}

	func test_uvPlaneSize_roundsUp() {
		XCTAssertEqual(OutputFormat.uvPlaneWidth(5), 3)
		XCTAssertEqual(OutputFormat.uvPlaneHeight(3), 2)
		XCTAssertEqual(OutputFormat.uvPlaneWidth(640), 320)
	}

	func test_capturePixelFormat_rgbaUsesBgra() {
		let format = NativeCamera.capturePixelFormat(for: .rgba,
				available: [kCVPixelFormatType_420YpCbCr8BiPlanarFullRange])
		XCTAssertEqual(format, kCVPixelFormatType_32BGRA)
	}

	func test_capturePixelFormat_lumaFormatsPreferFullRangeYuv() {
		let available = [kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
				kCVPixelFormatType_420YpCbCr8BiPlanarFullRange, kCVPixelFormatType_32BGRA]
		XCTAssertEqual(NativeCamera.capturePixelFormat(for: .grayscale, available: available),
				kCVPixelFormatType_420YpCbCr8BiPlanarFullRange)
		XCTAssertEqual(NativeCamera.capturePixelFormat(for: .yuvRaw, available: available),
				kCVPixelFormatType_420YpCbCr8BiPlanarFullRange)
	}

	func test_capturePixelFormat_fallsBackToVideoRangeYuv() {
		let format = NativeCamera.capturePixelFormat(for: .yuvRaw,
				available: [kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange])
		XCTAssertEqual(format, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)
	}

	func test_packPlane_dropsRowPadding() {
		let padded: [UInt8] = [1, 2, 0, 0, 3, 4, 0, 0]
		let packed = padded.withUnsafeBufferPointer {
			NativeCamera.packPlane($0.baseAddress!, bytesPerRow: 4, rowLength: 2, rows: 2)
		}
		XCTAssertEqual([UInt8](packed), [1, 2, 3, 4])
	}

	func test_packPlane_unpaddedCopiesAll() {
		let bytes: [UInt8] = [1, 2, 3, 4]
		let packed = bytes.withUnsafeBufferPointer {
			NativeCamera.packPlane($0.baseAddress!, bytesPerRow: 2, rowLength: 2, rows: 2)
		}
		XCTAssertEqual([UInt8](packed), bytes)
	}

	func test_bgraToRgba_swapsChannelsAndDropsPadding() {
		// 1×2 BGRA with 4 bytes of row padding
		let bgra: [UInt8] = [10, 20, 30, 0, 9, 9, 9, 9, 40, 50, 60, 0, 9, 9, 9, 9]
		let rgba = bgra.withUnsafeBufferPointer {
			NativeCamera.bgraToRgba($0.baseAddress!, bytesPerRow: 8, w: 1, h: 2)
		}
		XCTAssertEqual([UInt8](rgba), [30, 20, 10, 255, 60, 50, 40, 255])
	}

	func test_processPlane_uvPairsStayTogether() {
		let uv = Data([1, 11, 2, 12, 3, 13, 4, 14])
		let result = camera.processPlane(uv, w: 2, h: 2, bytesPerPixel: 2,
				transform: transform(degrees: 180))
		XCTAssertEqual([UInt8](result.data), [4, 14, 3, 13, 2, 12, 1, 11])
	}

	func test_planeTransform_forChroma_halvesScaleSizeRoundingUp() {
		let chroma = transform(degrees: 90, horizontal: true, scaleWidth: 5, scaleHeight: 3).forChroma
		XCTAssertEqual(chroma.degrees, 90)
		XCTAssertTrue(chroma.mirrorHorizontal)
		XCTAssertEqual(chroma.scaleWidth, 3)
		XCTAssertEqual(chroma.scaleHeight, 2)
	}

	func test_planeTransform_forChroma_keepsScalingDisabled() {
		let chroma = transform(degrees: 0, scaleWidth: 640, scaleHeight: 0).forChroma
		XCTAssertFalse(chroma.isScaling)
	}

	func test_processPlanes_yuvRaw_appendsAlignedChroma() {
		// 4×2 luma and its 2×1 chroma, rotated 90° and mirrored horizontally
		let planes = CapturedPlanes(main: Data([0, 1, 2, 3, 10, 11, 12, 13]), bytesPerPixel: 1,
				chroma: Data([50, 60, 51, 61]), width: 4, height: 2)
		let result = camera.processPlanes(planes, transform: transform(degrees: 90, horizontal: true))
		XCTAssertEqual(result.w, 2)
		XCTAssertEqual(result.h, 4)
		XCTAssertEqual(result.data.count, 2 * 4 + 1 * 2 * 2)
		XCTAssertEqual(result.data[0], 0, "the top-left pixel must be source pixel (0, 0)")
		XCTAssertEqual([UInt8](result.data.suffix(4)), [50, 60, 51, 61])
	}

	func test_processPlanes_yuvRaw_scalesChromaToHalfOfScaledLuma() {
		let planes = CapturedPlanes(main: Data(count: 8 * 8), bytesPerPixel: 1,
				chroma: Data(count: 4 * 4 * 2), width: 8, height: 8)
		let result = camera.processPlanes(planes, transform: transform(degrees: 0, scaleWidth: 5, scaleHeight: 3))
		XCTAssertEqual(result.w, 5)
		XCTAssertEqual(result.h, 3)
		XCTAssertEqual(result.data.count, 5 * 3 + 3 * 2 * 2)
	}

	func test_processPlanes_rgba_usesFourBytesPerPixel() {
		let planes = CapturedPlanes(main: Data([1, 2, 3, 4, 5, 6, 7, 8]), bytesPerPixel: 4,
				chroma: nil, width: 2, height: 1)
		let result = camera.processPlanes(planes, transform: transform(degrees: 0, horizontal: true))
		XCTAssertEqual([UInt8](result.data), [5, 6, 7, 8, 1, 2, 3, 4])
	}

	private func transform(degrees: Int, horizontal: Bool = false,
			scaleWidth: Int = 0, scaleHeight: Int = 0) -> PlaneTransform {
		return PlaneTransform(degrees: degrees, mirrorHorizontal: horizontal, mirrorVertical: false,
				scaleWidth: scaleWidth, scaleHeight: scaleHeight)
	}

	func test_extractPlanes_yuvRaw_producesNv12() throws {
		let buffer = try makeBiPlanarBuffer(width: 4, height: 2)
		let planes = try XCTUnwrap(NativeCamera.extractPlanes(from: buffer, format: .yuvRaw))
		XCTAssertEqual(planes.width, 4)
		XCTAssertEqual(planes.height, 2)
		XCTAssertEqual([UInt8](planes.main), [0, 1, 2, 3, 10, 11, 12, 13])
		XCTAssertEqual([UInt8](try XCTUnwrap(planes.chroma)), [100, 200, 101, 201])
	}

	func test_extractPlanes_grayscale_returnsLumaOnly() throws {
		let buffer = try makeBiPlanarBuffer(width: 4, height: 2)
		let planes = try XCTUnwrap(NativeCamera.extractPlanes(from: buffer, format: .grayscale))
		XCTAssertEqual([UInt8](planes.main), [0, 1, 2, 3, 10, 11, 12, 13])
		XCTAssertNil(planes.chroma)
	}

	func test_extractPlanes_formatMismatch_returnsNil() throws {
		let buffer = try makeBiPlanarBuffer(width: 4, height: 2)
		XCTAssertNil(NativeCamera.extractPlanes(from: buffer, format: .rgba))
	}

	/// Creates a full-range bi-planar 4:2:0 buffer whose luma is `row * 10 + col` and whose
	/// chroma pairs are `(100 + col, 200 + col)`.
	private func makeBiPlanarBuffer(width: Int, height: Int) throws -> CVPixelBuffer {
		var created: CVPixelBuffer?
		let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height,
				kCVPixelFormatType_420YpCbCr8BiPlanarFullRange, nil, &created)
		XCTAssertEqual(status, kCVReturnSuccess)
		let buffer = try XCTUnwrap(created)

		CVPixelBufferLockBaseAddress(buffer, [])
		defer { CVPixelBufferUnlockBaseAddress(buffer, []) }

		let yBase = try XCTUnwrap(CVPixelBufferGetBaseAddressOfPlane(buffer, 0)).assumingMemoryBound(to: UInt8.self)
		let yStride = CVPixelBufferGetBytesPerRowOfPlane(buffer, 0)
		for row in 0..<height {
			for col in 0..<width {
				yBase[row * yStride + col] = UInt8(row * 10 + col)
			}
		}

		let uvBase = try XCTUnwrap(CVPixelBufferGetBaseAddressOfPlane(buffer, 1)).assumingMemoryBound(to: UInt8.self)
		let uvStride = CVPixelBufferGetBytesPerRowOfPlane(buffer, 1)
		for row in 0..<OutputFormat.uvPlaneHeight(height) {
			for col in 0..<OutputFormat.uvPlaneWidth(width) {
				uvBase[row * uvStride + col * 2] = UInt8(100 + col)
				uvBase[row * uvStride + col * 2 + 1] = UInt8(200 + col)
			}
		}
		return buffer
	}
}
