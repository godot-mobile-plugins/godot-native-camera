//
// © 2026-present https://github.com/cengiz-pz
//
// FrameRequestTests.mm
// Unit tests for FrameRequest: verifies that it correctly reads values from a
// Godot Dictionary and falls back to safe defaults when keys are missing.
//
// Build requirement: Godot core headers on CPPPATH (see native_camera_test_helpers.h).
//

#import <XCTest/XCTest.h>

#include "core/string/ustring.h"
#include "core/variant/dictionary.h"
#include "core/variant/variant.h"

#import "frame_request.h"
#import "native_camera_test_helpers.h"

// ---------------------------------------------------------------------------
// Helpers – build typed Godot Dictionaries from plain C values
// ---------------------------------------------------------------------------

static Dictionary make_full_request_dict() {
	Dictionary d;
	d[String("camera_id")] = String("test-camera-id-42");
	d[String("width")] = (int64_t)1280;
	d[String("height")] = (int64_t)720;
	d[String("frames_to_skip")] = (int64_t)3;
	d[String("rotation")] = (int64_t)270;
	d[String("output_format")] = (int64_t)2;
	d[String("scale_width")] = (int64_t)0;
	d[String("scale_height")] = (int64_t)0;
	d[String("auto_upright")] = false;
	return d;
}

static Dictionary make_empty_dict() {
	return Dictionary();
}

static Dictionary make_partial_dict_camera_only() {
	Dictionary d;
	d[String("camera_id")] = String("only-camera");
	return d;
}

static Dictionary make_mirror_dict(bool mirrorH, bool mirrorV) {
	Dictionary d = make_full_request_dict();
	d[String("mirror_horizontal")] = mirrorH;
	d[String("mirror_vertical")] = mirrorV;
	return d;
}

static Dictionary make_scaled_dict(int64_t sw, int64_t sh) {
	Dictionary d = make_full_request_dict();
	d[String("scale_width")] = sw;
	d[String("scale_height")] = sh;
	return d;
}

/// Full dict with auto_upright = true; every other field is at its normal value.
static Dictionary make_auto_upright_dict() {
	Dictionary d = make_full_request_dict();
	d[String("auto_upright")] = true;
	return d;
}

/// Full dict with auto_upright = true and a front-facing camera id.
static Dictionary make_front_camera_auto_upright_dict() {
	Dictionary d = make_auto_upright_dict();
	d[String("camera_id")] = String("front-camera-id");
	return d;
}

// ---------------------------------------------------------------------------
// Test Suite
// ---------------------------------------------------------------------------

@interface FrameRequestTests : XCTestCase
@end

@implementation FrameRequestTests

// MARK: - Full dictionary

- (void)test_cameraId_fullDict_returnsCorrectString {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqualObjects(req.cameraId, @"test-camera-id-42");
}

- (void)test_width_fullDict_returnsCorrectValue {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.width, 1280);
}

- (void)test_height_fullDict_returnsCorrectValue {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.height, 720);
}

- (void)test_framesToSkip_fullDict_returnsCorrectValue {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.framesToSkip, 3);
}

- (void)test_rotation_fullDict_returnsCorrectValue {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.rotation, 270);
}

- (void)test_outputFormat_fullDict_returnsCorrectValue {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.outputFormat, 2);
}

// MARK: - Empty dictionary → defaults

- (void)test_cameraId_emptyDict_returnsEmptyString {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqualObjects(req.cameraId, @"");
}

- (void)test_width_emptyDict_returns640 {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.width, 640);
}

- (void)test_height_emptyDict_returns480 {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.height, 480);
}

- (void)test_framesToSkip_emptyDict_returnsZero {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.framesToSkip, 0);
}

- (void)test_rotation_emptyDict_returnsZero {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.rotation, 0);
}

- (void)test_outputFormat_emptyDict_returnsRgba {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.outputFormat, 0);
}

// MARK: - Partial dictionary

- (void)test_cameraId_partialDict_returnsValue {
	Dictionary d = make_partial_dict_camera_only();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqualObjects(req.cameraId, @"only-camera");
}

- (void)test_missingNumericKeys_fallBackToDefaults {
	Dictionary d = make_partial_dict_camera_only();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.width, 640);
	XCTAssertEqual(req.height, 480);
	XCTAssertEqual(req.framesToSkip, 0);
	XCTAssertEqual(req.rotation, 0);
	XCTAssertEqual(req.outputFormat, 0);
}

// MARK: - Output format variants

- (void)test_outputFormat_grayscaleExplicit_returnsOne {
	Dictionary d;
	d[String("output_format")] = (int64_t)1;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.outputFormat, 1);
}

- (void)test_outputFormat_unknownValue_returnsRgba {
	Dictionary d;
	d[String("output_format")] = (int64_t)7;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.outputFormat, 0);
}

- (void)test_outputFormat_negativeValue_returnsRgba {
	Dictionary d;
	d[String("output_format")] = (int64_t)-1;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.outputFormat, 0);
}

// MARK: - Boundary / edge values

- (void)test_width_zeroValue_isPreserved {
	Dictionary d;
	d[String("width")] = (int64_t)0;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.width, 0);
}

- (void)test_framesToSkip_largeValue_isPreserved {
	Dictionary d;
	d[String("frames_to_skip")] = (int64_t)120;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.framesToSkip, 120);
}

- (void)test_rotation_allCardinalAngles_arePreserved {
	for (int angle : { 0, 90, 180, 270 }) {
		Dictionary d;
		d[String("rotation")] = (int64_t)angle;
		FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
		XCTAssertEqual(req.rotation, angle, @"Rotation angle %d not preserved", angle);
	}
}

// MARK: - Unicode camera ID

- (void)test_cameraId_unicodeCharacters_roundTrip {
	Dictionary d;
	// Use String::utf8() to explicitly parse the C-string literal as UTF-8
	d[String("camera_id")] = String::utf8("カメラ:0");
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqualObjects(req.cameraId, @"カメラ:0");
}

// MARK: - Mirror flags

- (void)test_isMirrorHorizontal_fullDict_returnsFalse {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorHorizontal);
}

- (void)test_isMirrorHorizontal_trueExplicit_returnsTrue {
	Dictionary d = make_mirror_dict(true, false);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isMirrorHorizontal);
}

- (void)test_isMirrorHorizontal_emptyDict_returnsFalse {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorHorizontal);
}

- (void)test_isMirrorHorizontal_falseExplicit_returnsFalse {
	Dictionary d = make_mirror_dict(false, false);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorHorizontal);
}

- (void)test_isMirrorVertical_fullDict_returnsFalse {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorVertical);
}

- (void)test_isMirrorVertical_trueExplicit_returnsTrue {
	Dictionary d = make_mirror_dict(false, true);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isMirrorVertical);
}

- (void)test_isMirrorVertical_emptyDict_returnsFalse {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorVertical);
}

- (void)test_isMirrorVertical_falseExplicit_returnsFalse {
	Dictionary d = make_mirror_dict(false, false);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorVertical);
}

- (void)test_mirrorBoth_bothTrue {
	Dictionary d = make_mirror_dict(true, true);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isMirrorHorizontal);
	XCTAssertTrue(req.isMirrorVertical);
}

- (void)test_mirrorHorizontalOnly_verticalFalse {
	Dictionary d = make_mirror_dict(true, false);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isMirrorHorizontal);
	XCTAssertFalse(req.isMirrorVertical);
}

- (void)test_mirrorVerticalOnly_horizontalFalse {
	Dictionary d = make_mirror_dict(false, true);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorHorizontal);
	XCTAssertTrue(req.isMirrorVertical);
}

- (void)test_missingMirrorKeys_partialDict_defaultToFalse {
	Dictionary d = make_partial_dict_camera_only();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isMirrorHorizontal);
	XCTAssertFalse(req.isMirrorVertical);
}

// MARK: - scaleWidth

- (void)test_scaleWidth_fullDict_returnsZero {
	// fullDict stores scale_width = 0 (disabled)
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 0);
}

- (void)test_scaleWidth_emptyDict_returnsZero {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 0);
}

- (void)test_scaleWidth_partialDict_returnsZero {
	Dictionary d = make_partial_dict_camera_only();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 0);
}

- (void)test_scaleWidth_explicitValue_returnsValue {
	Dictionary d = make_scaled_dict(640, 360);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 640);
}

- (void)test_scaleWidth_largeValue_isPreserved {
	Dictionary d;
	d[String("scale_width")] = (int64_t)3840;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 3840);
}

// MARK: - scaleHeight

- (void)test_scaleHeight_fullDict_returnsZero {
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleHeight, 0);
}

- (void)test_scaleHeight_emptyDict_returnsZero {
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleHeight, 0);
}

- (void)test_scaleHeight_partialDict_returnsZero {
	Dictionary d = make_partial_dict_camera_only();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleHeight, 0);
}

- (void)test_scaleHeight_explicitValue_returnsValue {
	Dictionary d = make_scaled_dict(640, 360);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleHeight, 360);
}

- (void)test_scaleHeight_largeValue_isPreserved {
	Dictionary d;
	d[String("scale_height")] = (int64_t)2160;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleHeight, 2160);
}

// MARK: - Scale combined

- (void)test_scaleBoth_bothDimensionsPopulated {
	Dictionary d = make_scaled_dict(640, 360);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 640);
	XCTAssertEqual(req.scaleHeight, 360);
}

- (void)test_scaleIdentity_dimensionsEqualCaptureSize {
	Dictionary d = make_scaled_dict(1280, 720);
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 1280);
	XCTAssertEqual(req.scaleHeight, 720);
}

- (void)test_scaleWidthOnly_heightRemainsZero {
	Dictionary d = make_full_request_dict();
	d[String("scale_width")] = (int64_t)640;
	// scale_height is 0 from fullDict
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 640);
	XCTAssertEqual(req.scaleHeight, 0);
}

- (void)test_scaleHeightOnly_widthRemainsZero {
	Dictionary d = make_full_request_dict();
	d[String("scale_height")] = (int64_t)360;
	// scale_width is 0 from fullDict
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertEqual(req.scaleWidth, 0);
	XCTAssertEqual(req.scaleHeight, 360);
}

// MARK: - isAutoUpright

- (void)test_isAutoUpright_fullDict_returnsFalse {
	// fullDict now includes auto_upright = false explicitly.
	Dictionary d = make_full_request_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isAutoUpright);
}

- (void)test_isAutoUpright_emptyDict_returnsFalse {
	// Missing key must default to NO — the feature is strictly opt-in.
	Dictionary d = make_empty_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isAutoUpright);
}

- (void)test_isAutoUpright_partialDict_returnsFalse {
	Dictionary d = make_partial_dict_camera_only();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isAutoUpright);
}

- (void)test_isAutoUpright_trueExplicit_returnsTrue {
	Dictionary d = make_auto_upright_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isAutoUpright);
}

- (void)test_isAutoUpright_falseExplicit_returnsFalse {
	// Explicit false must not be treated the same as a missing key.
	Dictionary d;
	d[String("auto_upright")] = false;
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertFalse(req.isAutoUpright);
}

- (void)test_isAutoUpright_frontCameraAutoUprightDict_trueAndCorrectCameraId {
	// auto_upright and camera_id are independent fields and must not interfere.
	Dictionary d = make_front_camera_auto_upright_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isAutoUpright);
	XCTAssertEqualObjects(req.cameraId, @"front-camera-id");
}

- (void)test_isAutoUpright_doesNotAffectRotationGetter {
	// FrameRequest is a pure data wrapper; enabling auto_upright must leave
	// the stored rotation value untouched.  It is the plugin (NativeCamera),
	// not FrameRequest, that decides which rotation to apply at runtime.
	Dictionary d = make_auto_upright_dict(); // rotation = 270 from fullDict
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isAutoUpright);
	XCTAssertEqual(req.rotation, 270);
}

- (void)test_isAutoUpright_doesNotAffectOtherGetters {
	// Enabling auto_upright must not silently flip other boolean flags.
	Dictionary d = make_auto_upright_dict();
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&d];
	XCTAssertTrue(req.isAutoUpright);
	XCTAssertEqual(req.outputFormat, 2); // from fullDict
	XCTAssertFalse(req.isMirrorHorizontal);
	XCTAssertFalse(req.isMirrorVertical);
}

@end
