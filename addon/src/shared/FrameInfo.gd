#
# © 2026-present https://github.com/cengiz-pz
#

class_name FrameInfo extends RefCounted

const DATA_BUFFER_PROPERTY := &"buffer"
const DATA_WIDTH_PROPERTY := &"width"
const DATA_HEIGHT_PROPERTY := &"height"
const DATA_ROTATION_PROPERTY := &"rotation"
const DATA_OUTPUT_FORMAT_PROPERTY := &"output_format"

var _data: Dictionary


func _init(a_data: Dictionary):
	_data = a_data


## Returns the frame's pixel data, laid out as described by [method get_output_format].
func get_buffer() -> PackedByteArray:
	return _data[DATA_BUFFER_PROPERTY] if _data.has(DATA_BUFFER_PROPERTY) else PackedByteArray()


func get_width() -> int:
	return _data[DATA_WIDTH_PROPERTY] if _data.has(DATA_WIDTH_PROPERTY) else 0


func get_height() -> int:
	return _data[DATA_HEIGHT_PROPERTY] if _data.has(DATA_HEIGHT_PROPERTY) else 0


func get_rotation() -> int:
	return _data[DATA_ROTATION_PROPERTY] if _data.has(DATA_ROTATION_PROPERTY) else 0


## Returns the pixel format of [method get_buffer]. Defaults to RGBA when the value is unavailable.
func get_output_format() -> FeedRequest.OutputFormat:
	return (
		_data[DATA_OUTPUT_FORMAT_PROPERTY] if _data.has(DATA_OUTPUT_FORMAT_PROPERTY) else FeedRequest.OutputFormat.RGBA
	)


## Returns the luma (Y) plane: [code]width * height[/code] bytes. For grayscale frames this is
## the whole buffer. Empty for RGBA frames.
func get_y_plane() -> PackedByteArray:
	match get_output_format():
		FeedRequest.OutputFormat.GRAYSCALE:
			return get_buffer()
		FeedRequest.OutputFormat.YUV_RAW:
			return get_buffer().slice(0, get_width() * get_height())
	return PackedByteArray()


## Returns the interleaved chroma (UV) plane of a raw YUV frame: [code]get_uv_width() *
## get_uv_height()[/code] pairs of U and V bytes. Empty for RGBA and grayscale frames.
func get_uv_plane() -> PackedByteArray:
	if get_output_format() != FeedRequest.OutputFormat.YUV_RAW:
		return PackedByteArray()
	var __y_size: int = get_width() * get_height()
	return get_buffer().slice(__y_size, __y_size + get_uv_width() * get_uv_height() * 2)


## Returns the width of the chroma (UV) plane of a raw YUV frame, in UV pairs.
func get_uv_width() -> int:
	return ceili(get_width() / 2.0)


## Returns the height of the chroma (UV) plane of a raw YUV frame, in rows.
func get_uv_height() -> int:
	return ceili(get_height() / 2.0)


## Returns the frame as an RGBA image. Grayscale frames, and the luma of raw YUV frames, are
## converted to RGBA for display; use a shader to convert raw YUV frames to color.
func get_image() -> Image:
	var __is_rgba: bool = get_output_format() == FeedRequest.OutputFormat.RGBA
	var __img := Image.create_from_data(
		get_width(),
		get_height(),
		false,
		Image.FORMAT_RGBA8 if __is_rgba else Image.FORMAT_L8,
		get_buffer() if __is_rgba else get_y_plane()
	)

	if not __is_rgba:
		# Convert to RGBA for Godot texture display
		__img.convert(Image.FORMAT_RGBA8)

	return __img
