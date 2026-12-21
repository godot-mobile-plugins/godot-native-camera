//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera.model;

import org.godotengine.godot.Dictionary;
import org.godotengine.plugin.nativecamera.fixtures.FrameBufferFixtures;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNotSame;
import static org.junit.jupiter.api.Assertions.assertTrue;


/**
 * Unit tests for {@link FrameInfo}.
 *
 * <p>FrameInfo is a pure data-container; we verify that {@link FrameInfo#buildRawData()}
 * round-trips every field faithfully into the resulting {@link Dictionary}.
 */
public class FrameInfoTest {

	// -- buffer ------------------------------------------------------------

	@Test
	public void buildRawData_bufferMatchesInput() {
		byte[] buf = FrameBufferFixtures.redRGBA2x2();
		FrameInfo info = new FrameInfo(buf, 2, 2, 0, OutputFormat.RGBA);
		byte[] returned = (byte[]) info.buildRawData().get("buffer");
		assertArrayEquals(buf, returned);
	}

	@Test
	public void buildRawData_emptyBufferStoredCorrectly() {
		byte[] buf = new byte[0];
		FrameInfo info = new FrameInfo(buf, 0, 0, 0, OutputFormat.RGBA);
		byte[] returned = (byte[]) info.buildRawData().get("buffer");
		assertNotNull(returned);
		assertEquals(0, returned.length);
	}

	// -- width / height ----------------------------------------------------

	@Test
	public void buildRawData_widthAndHeightRoundTrip() {
		FrameInfo info = new FrameInfo(new byte[4], 640, 480, 0, OutputFormat.RGBA);
		Dictionary d = info.buildRawData();
		assertEquals(640, d.get("width"));
		assertEquals(480, d.get("height"));
	}

	@Test
	public void buildRawData_widthAndHeightAfterRotation90_reflect_swappedDimensions() {
		// The plugin swaps w/h when rotating 90°; FrameInfo just stores whatever is given.
		FrameInfo info = new FrameInfo(new byte[480 * 640 * 4], 480, 640, 90, OutputFormat.RGBA);
		Dictionary d = info.buildRawData();
		assertEquals(480, d.get("width"));
		assertEquals(640, d.get("height"));
	}

	// -- rotation ---------------------------------------------------------

	@Test
	public void buildRawData_rotationZeroStoredCorrectly() {
		FrameInfo info = new FrameInfo(new byte[4], 1, 1, 0, OutputFormat.RGBA);
		assertEquals(0, info.buildRawData().get("rotation"));
	}

	@Test
	public void buildRawData_rotation90StoredCorrectly() {
		FrameInfo info = new FrameInfo(new byte[4], 1, 1, 90, OutputFormat.RGBA);
		assertEquals(90, info.buildRawData().get("rotation"));
	}

	@Test
	public void buildRawData_rotation180StoredCorrectly() {
		FrameInfo info = new FrameInfo(new byte[4], 1, 1, 180, OutputFormat.RGBA);
		assertEquals(180, info.buildRawData().get("rotation"));
	}

	@Test
	public void buildRawData_rotation270StoredCorrectly() {
		FrameInfo info = new FrameInfo(new byte[4], 1, 1, 270, OutputFormat.RGBA);
		assertEquals(270, info.buildRawData().get("rotation"));
	}

	// -- outputFormat ------------------------------------------------------

	@Test
	public void buildRawData_outputFormatRgba() {
		FrameInfo info = new FrameInfo(new byte[16], 2, 2, 0, OutputFormat.RGBA);
		assertEquals(0, info.buildRawData().get("output_format"));
	}

	@Test
	public void buildRawData_outputFormatGrayscale() {
		FrameInfo info = new FrameInfo(new byte[4], 2, 2, 0, OutputFormat.GRAYSCALE);
		assertEquals(1, info.buildRawData().get("output_format"));
	}

	@Test
	public void buildRawData_outputFormatYuvRaw() {
		FrameInfo info = new FrameInfo(new byte[6], 2, 2, 0, OutputFormat.YUV_RAW);
		assertEquals(2, info.buildRawData().get("output_format"));
	}

	// -- key completeness -------------------------------------------------

	@Test
	public void buildRawData_containsAllExpectedKeys() {
		FrameInfo info = new FrameInfo(new byte[4], 2, 2, 0, OutputFormat.RGBA);
		Dictionary d = info.buildRawData();
		assertTrue(d.containsKey("buffer"));
		assertTrue(d.containsKey("width"));
		assertTrue(d.containsKey("height"));
		assertTrue(d.containsKey("rotation"));
		assertTrue(d.containsKey("output_format"));
	}

	@Test
	public void buildRawData_exactlyFiveKeys() {
		FrameInfo info = new FrameInfo(new byte[4], 2, 2, 0, OutputFormat.RGBA);
		assertEquals(5, info.buildRawData().size());
	}

	// -- independence of successive calls ---------------------------------

	@Test
	public void buildRawData_calledTwice_returnsDifferentDictInstances() {
		FrameInfo info = new FrameInfo(new byte[4], 2, 2, 0, OutputFormat.RGBA);
		Dictionary d1 = info.buildRawData();
		Dictionary d2 = info.buildRawData();
		assertNotSame(d1, d2);
	}
}
