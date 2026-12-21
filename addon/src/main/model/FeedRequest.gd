#
# © 2026-present https://github.com/cengiz-pz
#

class_name FeedRequest extends RefCounted

## Pixel format of the emitted frames. The values match the Android and iOS plugins.
enum OutputFormat {
	## 4 bytes per pixel: red, green, blue, alpha.
	RGBA = 0,
	## 1 byte per pixel: luma (the Y plane of the camera's YUV image).
	GRAYSCALE = 1,
	## YUV 4:2:0 in NV12 layout: the full-resolution Y plane, followed by a half-resolution plane
	## of interleaved U and V bytes. No color conversion is done, so frames can be converted by a
	## shader. See [method FrameInfo.get_y_plane] and [method FrameInfo.get_uv_plane].
	YUV_RAW = 2,
}

const DATA_CAMERA_ID_PROPERTY := &"camera_id"
const DATA_WIDTH_PROPERTY := &"width"
const DATA_HEIGHT_PROPERTY := &"height"
const DATA_FRAMES_TO_SKIP_PROPERTY := &"frames_to_skip"
const DATA_ROTATION_PROPERTY := &"rotation"
const DATA_OUTPUT_FORMAT_PROPERTY := &"output_format"
const DATA_MIRROR_HORIZONTAL_PROPERTY := &"mirror_horizontal"
const DATA_MIRROR_VERTICAL_PROPERTY := &"mirror_vertical"
const DATA_SCALE_WIDTH_PROPERTY := &"scale_width"
const DATA_SCALE_HEIGHT_PROPERTY := &"scale_height"
const DATA_AUTO_UPRIGHT_PROPERTY := &"auto_upright"

const DEFAULT_WIDTH: int = 1280
const DEFAULT_HEIGHT: int = 720
const DEFAULT_FRAMES_TO_SKIP: int = 40
const DEFAULT_ROTATION: int = 90
const DEFAULT_OUTPUT_FORMAT: OutputFormat = OutputFormat.RGBA
## A value of 0 disables post-capture scaling on that axis.
## Both scale_width and scale_height must be non-zero for scaling to take effect.
const DEFAULT_SCALE_WIDTH: int = 0
const DEFAULT_SCALE_HEIGHT: int = 0
## When true the plugin automatically corrects the frame orientation based on
## the camera sensor and the live device orientation. The manual [code]rotation[/code]
## field is ignored while this flag is active.
const DEFAULT_AUTO_UPRIGHT: bool = false

const DEFAULT_DATA: Dictionary = {
	DATA_WIDTH_PROPERTY: DEFAULT_WIDTH,
	DATA_HEIGHT_PROPERTY: DEFAULT_HEIGHT,
	DATA_FRAMES_TO_SKIP_PROPERTY: DEFAULT_FRAMES_TO_SKIP,
	DATA_ROTATION_PROPERTY: DEFAULT_ROTATION,
	DATA_OUTPUT_FORMAT_PROPERTY: DEFAULT_OUTPUT_FORMAT,
	DATA_MIRROR_HORIZONTAL_PROPERTY: false,
	DATA_MIRROR_VERTICAL_PROPERTY: false,
	DATA_SCALE_WIDTH_PROPERTY: DEFAULT_SCALE_WIDTH,
	DATA_SCALE_HEIGHT_PROPERTY: DEFAULT_SCALE_HEIGHT,
	DATA_AUTO_UPRIGHT_PROPERTY: DEFAULT_AUTO_UPRIGHT,
}

var _data: Dictionary


func _init(a_data: Dictionary = DEFAULT_DATA.duplicate()) -> void:
	_data = a_data


func set_camera_id(a_value: String) -> FeedRequest:
	_data[DATA_CAMERA_ID_PROPERTY] = a_value
	return self


func set_width(a_value: int) -> FeedRequest:
	_data[DATA_WIDTH_PROPERTY] = a_value
	return self


func set_height(a_value: int) -> FeedRequest:
	_data[DATA_HEIGHT_PROPERTY] = a_value
	return self


func set_frames_to_skip(a_value: int) -> FeedRequest:
	_data[DATA_FRAMES_TO_SKIP_PROPERTY] = a_value
	return self


func set_rotation(a_value: int) -> FeedRequest:
	_data[DATA_ROTATION_PROPERTY] = a_value
	return self


## Sets the pixel format of the emitted frames. Defaults to [constant OutputFormat.RGBA].
func set_output_format(a_value: OutputFormat) -> FeedRequest:
	_data[DATA_OUTPUT_FORMAT_PROPERTY] = a_value
	return self


func set_mirror_horizontal(a_value: bool) -> FeedRequest:
	_data[DATA_MIRROR_HORIZONTAL_PROPERTY] = a_value
	return self


func set_mirror_vertical(a_value: bool) -> FeedRequest:
	_data[DATA_MIRROR_VERTICAL_PROPERTY] = a_value
	return self


## Sets the target width (in pixels) to which the frame buffer is scaled after
## rotation and mirroring. Set to 0 (default) to disable scaling.
## Both scale_width and scale_height must be non-zero for scaling to take effect.
func set_scale_width(a_value: int) -> FeedRequest:
	_data[DATA_SCALE_WIDTH_PROPERTY] = a_value
	return self


## Sets the target height (in pixels) to which the frame buffer is scaled after
## rotation and mirroring. Set to 0 (default) to disable scaling.
## Both scale_width and scale_height must be non-zero for scaling to take effect.
func set_scale_height(a_value: int) -> FeedRequest:
	_data[DATA_SCALE_HEIGHT_PROPERTY] = a_value
	return self


## When enabled the plugin automatically computes the rotation required to
## produce an upright image by combining the camera sensor orientation with the
## live device orientation. The manual [code]rotation[/code] value is ignored
## while this flag is active. Defaults to [code]false[/code].
func set_auto_upright(a_value: bool) -> FeedRequest:
	_data[DATA_AUTO_UPRIGHT_PROPERTY] = a_value
	return self


func get_raw_data() -> Dictionary:
	return _data
