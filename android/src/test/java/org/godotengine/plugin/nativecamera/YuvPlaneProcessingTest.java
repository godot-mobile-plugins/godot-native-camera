//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera;

import java.nio.ByteBuffer;

import org.godotengine.plugin.nativecamera.model.OutputFormat;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertSame;


/**
 * Tests for the output formats and the per-plane helpers that build and process NV12 (raw YUV)
 * frames in {@link NativeCameraPlugin}.
 */
public class YuvPlaneProcessingTest {

	// -- OutputFormat --------------------------------------------------------

	@Test
	public void outputFormat_valuesMatchGdscriptEnum() {
		assertEquals(0, OutputFormat.RGBA.getValue());
		assertEquals(1, OutputFormat.GRAYSCALE.getValue());
		assertEquals(2, OutputFormat.YUV_RAW.getValue());
	}

	@Test
	public void outputFormat_fromValue_roundTrips() {
		for (OutputFormat format : OutputFormat.values()) {
			assertSame(format, OutputFormat.fromValue(format.getValue()));
		}
	}

	@Test
	public void outputFormat_fromValue_unknownDefaultsToRgba() {
		assertSame(OutputFormat.RGBA, OutputFormat.fromValue(-1));
		assertSame(OutputFormat.RGBA, OutputFormat.fromValue(3));
	}

	@Test
	public void outputFormat_frameSize() {
		assertEquals(640 * 480 * 4, OutputFormat.RGBA.frameSize(640, 480));
		assertEquals(640 * 480, OutputFormat.GRAYSCALE.frameSize(640, 480));
		assertEquals(640 * 480 * 3 / 2, OutputFormat.YUV_RAW.frameSize(640, 480));
	}

	@Test
	public void outputFormat_yuvFrameSize_oddDimensionsRoundChromaUp() {
		// 5×3 luma → 3×2 chroma pairs
		assertEquals(15 + 3 * 2 * 2, OutputFormat.YUV_RAW.frameSize(5, 3));
		assertEquals(3, OutputFormat.uvPlaneWidth(5));
		assertEquals(2, OutputFormat.uvPlaneHeight(3));
	}

	// -- interleaveChroma -----------------------------------------------------

	@Test
	public void interleaveChroma_planarPlanes() {
		// 2×2 chroma, pixel stride 1, row stride 2 (I420 style)
		ByteBuffer u = ByteBuffer.wrap(new byte[] {1, 2, 3, 4});
		ByteBuffer v = ByteBuffer.wrap(new byte[] {11, 12, 13, 14});
		byte[] out = new byte[8];

		NativeCameraPlugin.interleaveChroma(u, 2, 1, v, 2, 1, 2, 2, out);

		assertArrayEquals(new byte[] {1, 11, 2, 12, 3, 13, 4, 14}, out);
	}

	@Test
	public void interleaveChroma_semiPlanarPlanesWithRowPadding() {
		// NV12-like memory exposed as two views: pixel stride 2, row stride 6 (2 bytes padding)
		byte[] memory = {1, 11, 2, 12, 0, 0, 3, 13, 4, 14, 0, 0};
		ByteBuffer u = ByteBuffer.wrap(memory);
		ByteBuffer v = ByteBuffer.wrap(memory, 1, memory.length - 1).slice();
		byte[] out = new byte[8];

		NativeCameraPlugin.interleaveChroma(u, 6, 2, v, 6, 2, 2, 2, out);

		assertArrayEquals(new byte[] {1, 11, 2, 12, 3, 13, 4, 14}, out);
	}

	// -- per-plane rotation, mirroring and scaling ---------------------------

	@Test
	public void rotatePlane_twoBytesPerPixel_keepsUvPairsTogether() {
		// 2×1 plane of UV pairs: (1,11) (2,12)
		byte[] src = {1, 11, 2, 12};

		NativeCameraPlugin.RotationResult r = NativeCameraPlugin.rotatePlane(src, 2, 1, 2, 90);

		assertEquals(1, r.width);
		assertEquals(2, r.height);
		assertArrayEquals(new byte[] {1, 11, 2, 12}, r.buffer);
	}

	@Test
	public void rotatePlane_180_twoBytesPerPixel() {
		byte[] src = {1, 11, 2, 12, 3, 13, 4, 14};

		NativeCameraPlugin.RotationResult r = NativeCameraPlugin.rotatePlane(src, 2, 2, 2, 180);

		assertArrayEquals(new byte[] {4, 14, 3, 13, 2, 12, 1, 11}, r.buffer);
	}

	@Test
	public void rotatePlane_0_returnsSourceBuffer() {
		byte[] src = {1, 2, 3, 4};

		assertSame(src, NativeCameraPlugin.rotatePlane(src, 2, 2, 1, 0).buffer);
	}

	@Test
	public void mirrorPlane_horizontal_twoBytesPerPixel() {
		byte[] src = {1, 11, 2, 12};

		assertArrayEquals(new byte[] {2, 12, 1, 11}, NativeCameraPlugin.mirrorPlane(src, 2, 1, 2, true, false));
	}

	@Test
	public void scalePlane_twoBytesPerPixel_upscale() {
		byte[] src = {1, 11};

		assertArrayEquals(new byte[] {1, 11, 1, 11, 1, 11, 1, 11},
				NativeCameraPlugin.scalePlane(src, 1, 1, 2, 2, 2));
	}

	@Test
	public void processPlane_yuvFrame_lumaAndChromaStayAligned() {
		// 4×2 luma and its 2×1 chroma, rotated 90° and mirrored horizontally
		byte[] luma = {0, 1, 2, 3, 10, 11, 12, 13};
		byte[] chroma = {50, 60, 51, 61};

		NativeCameraPlugin.RotationResult y = NativeCameraPlugin.processPlane(luma, 4, 2, 1, 90, true, false, 0, 0);
		NativeCameraPlugin.RotationResult uv = NativeCameraPlugin.processPlane(chroma, 2, 1, 2, 90, true, false, 0, 0);

		assertEquals(2, y.width);
		assertEquals(4, y.height);
		assertEquals(OutputFormat.uvPlaneWidth(y.width), uv.width);
		assertEquals(OutputFormat.uvPlaneHeight(y.height), uv.height);
		// After rotating 90° clockwise and mirroring, the top-left luma pixel is source (0,0),
		// and the top chroma pair is the one that covered it.
		assertEquals(0, y.buffer[0]);
		assertArrayEquals(new byte[] {50, 60, 51, 61}, uv.buffer);
	}

	@Test
	public void processPlane_scalesToRequestedSize() {
		byte[] chroma = new byte[4 * 4 * 2];

		NativeCameraPlugin.RotationResult r = NativeCameraPlugin.processPlane(chroma, 4, 4, 2, 0, false, false,
				OutputFormat.uvPlaneWidth(5), OutputFormat.uvPlaneHeight(3));

		assertEquals(3, r.width);
		assertEquals(2, r.height);
		assertEquals(3 * 2 * 2, r.buffer.length);
	}

	@Test
	public void concat_appendsSecondBuffer() {
		assertArrayEquals(new byte[] {1, 2, 3}, NativeCameraPlugin.concat(new byte[] {1, 2}, new byte[] {3}));
	}
}
