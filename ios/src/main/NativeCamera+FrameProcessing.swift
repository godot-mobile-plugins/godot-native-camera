//
// © 2026-present https://github.com/cengiz-pz
//

import AVFoundation
import Foundation

/// The planes of a captured frame, tightly packed: RGBA pixels or the Y plane, plus the
/// interleaved UV plane of raw YUV frames.
struct CapturedPlanes {
	let main: Data
	/// Bytes per pixel of the main plane: 4 for RGBA, 1 for the Y plane.
	let bytesPerPixel: Int
	let chroma: Data?
	let width: Int
	let height: Int
}

/// Rotation, mirroring and scaling applied to each plane of a frame.
struct PlaneTransform {
	let degrees: Int
	let mirrorHorizontal: Bool
	let mirrorVertical: Bool
	/// Target size; scaling is applied only when both are greater than 0.
	let scaleWidth: Int
	let scaleHeight: Int

	var isScaling: Bool {
		return scaleWidth > 0 && scaleHeight > 0
	}

	/// The same transform for a half-resolution chroma plane.
	var forChroma: PlaneTransform {
		guard isScaling else { return self }
		return PlaneTransform(degrees: degrees, mirrorHorizontal: mirrorHorizontal, mirrorVertical: mirrorVertical,
				scaleWidth: OutputFormat.uvPlaneWidth(scaleWidth), scaleHeight: OutputFormat.uvPlaneHeight(scaleHeight))
	}
}

extension NativeCamera {

	/// Returns the capture pixel format for an output format: BGRA for RGBA frames, and
	/// bi-planar YUV 4:2:0 for grayscale and raw YUV frames, so that luma and chroma are read
	/// as captured. Full-range YUV is preferred, matching Android's YUV_420_888.
	internal static func capturePixelFormat(for format: OutputFormat, available: [OSType]) -> OSType {
		if format == .rgba {
			return kCVPixelFormatType_32BGRA
		}
		if available.contains(kCVPixelFormatType_420YpCbCr8BiPlanarFullRange) {
			return kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
		}
		return kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
	}

	/// Copies a captured pixel buffer into tightly packed planes for the requested format:
	/// RGBA pixels (from BGRA), or the Y plane, plus the interleaved UV plane for raw YUV.
	/// Returns nil when the buffer's pixel format does not match the request, which can
	/// happen briefly while a new feed's output settings take effect.
	internal static func extractPlanes(from imageBuffer: CVPixelBuffer, format: OutputFormat) -> CapturedPlanes? {
		CVPixelBufferLockBaseAddress(imageBuffer, .readOnly)
		defer { CVPixelBufferUnlockBaseAddress(imageBuffer, .readOnly) }

		let width = CVPixelBufferGetWidth(imageBuffer)
		let height = CVPixelBufferGetHeight(imageBuffer)
		let pixelFormat = CVPixelBufferGetPixelFormatType(imageBuffer)

		if format == .rgba {
			guard pixelFormat == kCVPixelFormatType_32BGRA,
				let base = CVPixelBufferGetBaseAddress(imageBuffer) else { return nil }
			let rgba = bgraToRgba(base.assumingMemoryBound(to: UInt8.self),
					bytesPerRow: CVPixelBufferGetBytesPerRow(imageBuffer), w: width, h: height)
			return CapturedPlanes(main: rgba, bytesPerPixel: 4, chroma: nil, width: width, height: height)
		}

		guard pixelFormat == kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
				|| pixelFormat == kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
			CVPixelBufferGetPlaneCount(imageBuffer) == 2,
			let yBase = CVPixelBufferGetBaseAddressOfPlane(imageBuffer, 0) else { return nil }

		let luma = packPlane(yBase.assumingMemoryBound(to: UInt8.self),
				bytesPerRow: CVPixelBufferGetBytesPerRowOfPlane(imageBuffer, 0),
				rowLength: width, rows: height)

		guard format == .yuvRaw else {
			return CapturedPlanes(main: luma, bytesPerPixel: 1, chroma: nil, width: width, height: height)
		}

		guard let uvBase = CVPixelBufferGetBaseAddressOfPlane(imageBuffer, 1) else { return nil }
		let chroma = packPlane(uvBase.assumingMemoryBound(to: UInt8.self),
				bytesPerRow: CVPixelBufferGetBytesPerRowOfPlane(imageBuffer, 1),
				rowLength: OutputFormat.uvPlaneWidth(width) * 2, rows: OutputFormat.uvPlaneHeight(height))
		return CapturedPlanes(main: luma, bytesPerPixel: 1, chroma: chroma, width: width, height: height)
	}

	/// Copies `rows` rows of `rowLength` bytes, dropping any padding at the end of each row.
	internal static func packPlane(_ base: UnsafePointer<UInt8>, bytesPerRow: Int,
			rowLength: Int, rows: Int) -> Data {
		if bytesPerRow == rowLength {
			return Data(bytes: base, count: rowLength * rows)
		}
		var data = Data(capacity: rowLength * rows)
		for row in 0..<rows {
			data.append(base + row * bytesPerRow, count: rowLength)
		}
		return data
	}

	/// Converts BGRA pixels to RGBA, which Android also emits, dropping any row padding.
	internal static func bgraToRgba(_ bgra: UnsafePointer<UInt8>, bytesPerRow: Int, w: Int, h: Int) -> Data {
		var rgba = [UInt8](repeating: 0, count: w * h * 4)
		for y in 0..<h {
			let srcRow = y * bytesPerRow
			let dstRow = y * w * 4
			for x in 0..<w {
				let src = srcRow + x * 4
				let dst = dstRow + x * 4
				rgba[dst] = bgra[src + 2] // R
				rgba[dst + 1] = bgra[src + 1] // G
				rgba[dst + 2] = bgra[src] // B
				rgba[dst + 3] = 255 // A
			}
		}
		return Data(rgba)
	}

	/// Applies `transform` to each captured plane, in the same order as on Android, and
	/// returns the emitted buffer: the main plane, followed by the chroma plane of raw YUV
	/// frames. The chroma plane is transformed at half resolution, so the planes stay aligned.
	internal func processPlanes(_ planes: CapturedPlanes, transform: PlaneTransform) -> (data: Data, w: Int, h: Int) {
		var main = processPlane(planes.main, w: planes.width, h: planes.height,
				bytesPerPixel: planes.bytesPerPixel, transform: transform)

		if let chroma = planes.chroma {
			let processedChroma = processPlane(chroma,
					w: OutputFormat.uvPlaneWidth(planes.width), h: OutputFormat.uvPlaneHeight(planes.height),
					bytesPerPixel: 2, transform: transform.forChroma)
			main.data.append(processedChroma.data)
		}
		return main
	}

	/// Rotates, then mirrors, then scales one plane of `bytesPerPixel` bytes per pixel.
	/// Scaling is applied last so that the scale size describes the emitted dimensions.
	internal func processPlane(_ src: Data, w: Int, h: Int, bytesPerPixel: Int,
			transform: PlaneTransform) -> (data: Data, w: Int, h: Int) {
		let rotated = rotateData(src, w: w, h: h, degrees: transform.degrees, bytesPerPixel: bytesPerPixel)
		let mirrored = mirrorData(rotated.data, w: rotated.w, h: rotated.h, bytesPerPixel: bytesPerPixel,
				horizontal: transform.mirrorHorizontal, vertical: transform.mirrorVertical)
		guard transform.isScaling else { return mirrored }
		return scaleData(mirrored.data, srcW: mirrored.w, srcH: mirrored.h,
				dstW: transform.scaleWidth, dstH: transform.scaleHeight, bytesPerPixel: bytesPerPixel)
	}

	internal func rotateData(_ src: Data, w: Int, h: Int, degrees: Int,
			bytesPerPixel: Int) -> (data: Data, w: Int, h: Int) {
		let normalizedDegrees = ((degrees % 360) + 360) % 360
		if normalizedDegrees == 0 { return (src, w, h) }

		let newW = (normalizedDegrees == 90 || normalizedDegrees == 270) ? h : w
		let newH = (normalizedDegrees == 90 || normalizedDegrees == 270) ? w : h
		var dst = [UInt8](repeating: 0, count: src.count)
		let srcArray = [UInt8](src)

		for y in 0..<h {
			for x in 0..<w {
				var dx = 0, dy = 0
				switch normalizedDegrees {
				case 90:
					dx = h - 1 - y
					dy = x
				case 180:
					dx = w - 1 - x
					dy = h - 1 - y
				case 270:
					dx = y
					dy = w - 1 - x
				default: break
				}

				let srcIdx = (y * w + x) * bytesPerPixel
				let dstIdx = (dy * newW + dx) * bytesPerPixel

				for i in 0..<bytesPerPixel {
					dst[dstIdx + i] = srcArray[srcIdx + i]
				}
			}
		}
		return (Data(dst), newW, newH)
	}

	/// Flips a pixel buffer horizontally, vertically, or both.
	/// Dimensions are preserved — only pixel positions are rearranged.
	/// Applied after rotation, matching Android post-processing order.
	internal func mirrorData(_ src: Data, w: Int, h: Int, bytesPerPixel: Int,
			horizontal: Bool, vertical: Bool) -> (data: Data, w: Int, h: Int) {
		guard horizontal || vertical else { return (src, w, h) }
		var dst = [UInt8](repeating: 0, count: src.count)
		let srcArray = [UInt8](src)

		for y in 0..<h {
			let dy = vertical ? (h - 1 - y) : y
			for x in 0..<w {
				let dx = horizontal ? (w - 1 - x) : x
				let srcIdx = (y * w + x) * bytesPerPixel
				let dstIdx = (dy * w + dx) * bytesPerPixel
				for i in 0..<bytesPerPixel {
					dst[dstIdx + i] = srcArray[srcIdx + i]
				}
			}
		}
		return (Data(dst), w, h)
	}

	/// Scales a pixel buffer to `dstW × dstH` using nearest-neighbour interpolation.
	/// Applied after rotation and mirroring — the last post-processing step before emit.
	/// Supports any number of bytes per pixel: 4 for RGBA, 1 for luma and 2 for UV pairs.
	internal func scaleData(_ src: Data, srcW: Int, srcH: Int,
			dstW: Int, dstH: Int, bytesPerPixel: Int) -> (data: Data, w: Int, h: Int) {
		var dst = [UInt8](repeating: 0, count: dstW * dstH * bytesPerPixel)
		let srcArray = [UInt8](src)

		for dy in 0..<dstH {
			let sy = dy * srcH / dstH
			for dx in 0..<dstW {
				let sx = dx * srcW / dstW
				let srcIdx = (sy * srcW + sx) * bytesPerPixel
				let dstIdx = (dy * dstW + dx) * bytesPerPixel
				for i in 0..<bytesPerPixel {
					dst[dstIdx + i] = srcArray[srcIdx + i]
				}
			}
		}
		return (Data(dst), dstW, dstH)
	}
}
