#
# Copyright (c) 2026-present Godot Mobile Plugins (https://github.com/godot-mobile-plugins)
#

# Checks how the NativeCamera node behaves when the mobile (Android/iOS) part of the plugin is
# missing, as on a desktop build: it must report the missing singleton and fail safely. The tests
# run on a Godot editor build, like a project run from the editor, so the missing singleton is
# reported as a warning; exported builds report it as an error.
#
# The model tests check that the GDScript classes read and write the dictionary keys used by the
# Android and iOS plugins. The last tests replace the native singleton with FakeSingleton to check
# that the node forwards method calls to it and re-emits its signals.
extends IntegrationTest

const SINGLETON_NAME: String = "NativeCameraPlugin"
const NOT_INITIALIZED: String = "NativeCameraPlugin plugin not initialized"

# Signal names emitted by the Android and iOS plugins, and their argument counts
const NATIVE_SIGNALS: Dictionary = {
	"camera_permission_granted": 0,
	"camera_permission_denied": 0,
	"frame_available": 1,
	"zoom_changed": 1,
}


# Stands in for the native singleton: declares the native signals and records method calls
class FakeSingleton:
	extends Object

	signal camera_permission_granted
	signal camera_permission_denied
	signal frame_available(data: Dictionary)
	signal zoom_changed(factor: float)

	var calls: Array = []
	var cameras: Array = []

	func has_camera_permission() -> bool:
		calls.append(["has_camera_permission"])
		return true

	func request_camera_permission() -> void:
		calls.append(["request_camera_permission"])

	func get_all_cameras() -> Array:
		calls.append(["get_all_cameras"])
		return cameras

	func start(a_request: Dictionary) -> void:
		calls.append(["start", a_request])

	func stop() -> void:
		calls.append(["stop"])

	func set_zoom(a_factor: float) -> void:
		calls.append(["set_zoom", a_factor])

	func set_flashlight(a_on: bool) -> void:
		calls.append(["set_flashlight", a_on])


var _node: NativeCamera
var _fake: FakeSingleton


func before_each() -> void:
	_node = NativeCamera.new()


func after_each() -> void:
	if is_instance_valid(_node):
		_node.free()
	_node = null
	if is_instance_valid(_fake):
		_fake.free()
	_fake = null


func test_native_singleton_is_not_available() -> void:
	assert_false(Engine.has_singleton(SINGLETON_NAME), "no native plugin is expected in headless desktop Godot")


func test_ready_warns_about_missing_singleton() -> void:
	await _add_node()


func test_methods_fail_safely_without_native_plugin() -> void:
	await _add_node()
	assert_false(_node.has_camera_permission(), "has_camera_permission() must be false without the native plugin")
	assert_true(_node.get_all_cameras().is_empty(), "get_all_cameras() must be empty without the native plugin")
	_node.request_camera_permission()
	_node.start(_node.create_feed_request())
	_node.stop()
	_node.set_zoom(2.0)
	_node.set_flashlight(true)
	expect_error(NOT_INITIALIZED, 7)


func test_application_resumed_retries_singleton_lookup() -> void:
	await _add_node()
	_node.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)


func test_signals_are_declared() -> void:
	for __name: String in NATIVE_SIGNALS:
		assert_true(_node.has_signal(__name), "%s signal must exist" % __name)
		assert_eq(_signal_args(__name).size(), NATIVE_SIGNALS[__name], "%s argument count" % __name)
	var __frame_args: Array = _signal_args("frame_available")
	if __frame_args.size() == 1:
		assert_eq(__frame_args[0].type, TYPE_OBJECT, "frame_available argument must be an object")
	var __zoom_args: Array = _signal_args("zoom_changed")
	if __zoom_args.size() == 1:
		assert_eq(__zoom_args[0].type, TYPE_FLOAT, "zoom_changed argument must be a float")


func test_feed_request_defaults() -> void:
	var __data: Dictionary = FeedRequest.new().get_raw_data()
	assert_eq(__data, FeedRequest.DEFAULT_DATA, "a new request must hold the default values")
	assert_eq(__data["width"], 1280)
	assert_eq(__data["height"], 720)
	assert_eq(__data["frames_to_skip"], 40)
	assert_eq(__data["rotation"], 90)
	assert_eq(__data["output_format"], FeedRequest.OutputFormat.RGBA, "frames must default to RGBA")


func test_feed_request_writes_native_keys() -> void:
	var __data: Dictionary = (
		FeedRequest
		. new()
		. set_camera_id("1")
		. set_width(640)
		. set_height(480)
		. set_frames_to_skip(5)
		. set_rotation(180)
		. set_output_format(FeedRequest.OutputFormat.YUV_RAW)
		. set_mirror_horizontal(true)
		. set_mirror_vertical(true)
		. set_scale_width(320)
		. set_scale_height(240)
		. set_auto_upright(true)
		. get_raw_data()
	)
	assert_eq(
		__data,
		{
			"camera_id": "1",
			"width": 640,
			"height": 480,
			"frames_to_skip": 5,
			"rotation": 180,
			"output_format": 2,
			"mirror_horizontal": true,
			"mirror_vertical": true,
			"scale_width": 320,
			"scale_height": 240,
			"auto_upright": true,
		}
	)


func test_feed_requests_do_not_share_defaults() -> void:
	FeedRequest.new().set_width(1)
	assert_eq(FeedRequest.new().get_raw_data()["width"], FeedRequest.DEFAULT_WIDTH, "defaults must not change")


func test_create_feed_request_uses_node_properties() -> void:
	_node.frame_width = 800
	_node.frame_height = 600
	_node.frames_to_skip = 3
	_node.frame_rotation = 270
	_node.output_format = FeedRequest.OutputFormat.GRAYSCALE
	_node.mirror_horizontal = true
	_node.mirror_vertical = false
	_node.scale_width = 400
	_node.scale_height = 300
	_node.auto_upright = true
	var __data: Dictionary = _node.create_feed_request().get_raw_data()
	assert_eq(__data["width"], 800)
	assert_eq(__data["height"], 600)
	assert_eq(__data["frames_to_skip"], 3)
	assert_eq(__data["rotation"], 270)
	assert_eq(__data["output_format"], FeedRequest.OutputFormat.GRAYSCALE)
	assert_eq(__data["mirror_horizontal"], true)
	assert_eq(__data["mirror_vertical"], false)
	assert_eq(__data["scale_width"], 400)
	assert_eq(__data["scale_height"], 300)
	assert_eq(__data["auto_upright"], true)


func test_camera_info_reads_native_keys() -> void:
	var __data: Dictionary = {
		"camera_id": "0",
		"is_front_facing": true,
		"output_sizes": [{"width": 1920, "height": 1080}, {"width": 640, "height": 480}],
		"sensor_orientation": 270,
		"min_zoom": 0.5,
		"max_zoom": 10.0,
		"has_flash": true,
	}
	var __info: CameraInfo = CameraInfo.new(__data)
	assert_eq(__info.get_camera_id(), "0")
	assert_true(__info.is_front_facing(), "is_front_facing must be read from the native data")
	assert_eq(__info.get_sensor_orientation(), 270)
	assert_eq(__info.get_min_zoom(), 0.5)
	assert_eq(__info.get_max_zoom(), 10.0)
	assert_true(__info.has_flash(), "has_flash must be read from the native data")
	var __sizes: Array[FrameSize] = __info.get_output_sizes()
	assert_eq(__sizes.size(), 2)
	if __sizes.size() == 2:
		assert_eq([__sizes[0].get_width(), __sizes[0].get_height()], [1920, 1080])
		assert_eq([__sizes[1].get_width(), __sizes[1].get_height()], [640, 480])


func test_camera_info_defaults_for_missing_keys() -> void:
	var __info: CameraInfo = CameraInfo.new({"output_sizes": []})
	assert_eq(__info.get_camera_id(), "")
	assert_false(__info.is_front_facing(), "is_front_facing must default to false")
	assert_eq(__info.get_sensor_orientation(), 0)
	assert_eq(__info.get_min_zoom(), 1.0)
	assert_eq(__info.get_max_zoom(), 1.0)
	assert_false(__info.has_flash(), "has_flash must default to false")
	assert_true(__info.get_output_sizes().is_empty(), "no output sizes expected")


func test_frame_info_reads_native_keys() -> void:
	var __buffer: PackedByteArray = PackedByteArray([1, 2, 3, 4, 5, 6, 7, 8])
	var __info: FrameInfo = FrameInfo.new(
		{"buffer": __buffer, "width": 2, "height": 1, "rotation": 90, "output_format": 1}
	)
	assert_eq(__info.get_buffer(), __buffer)
	assert_eq(__info.get_width(), 2)
	assert_eq(__info.get_height(), 1)
	assert_eq(__info.get_rotation(), 90)
	assert_eq(__info.get_output_format(), FeedRequest.OutputFormat.GRAYSCALE, "format must be read from native data")


func test_frame_info_defaults_to_rgba() -> void:
	var __info: FrameInfo = FrameInfo.new({})
	assert_eq(__info.get_output_format(), FeedRequest.OutputFormat.RGBA)
	assert_true(__info.get_buffer().is_empty(), "the buffer must default to empty")
	assert_true(__info.get_y_plane().is_empty(), "RGBA frames have no Y plane")
	assert_true(__info.get_uv_plane().is_empty(), "RGBA frames have no UV plane")


func test_frame_info_builds_rgba_image() -> void:
	var __info: FrameInfo = FrameInfo.new(
		{"buffer": PackedByteArray([255, 0, 0, 255, 0, 0, 255, 255]), "width": 2, "height": 1, "output_format": 0}
	)
	var __image: Image = __info.get_image()
	assert_not_null(__image, "get_image() must return an image")
	if __image:
		assert_eq(__image.get_size(), Vector2i(2, 1))
		assert_eq(__image.get_format(), Image.FORMAT_RGBA8)
		assert_eq(__image.get_pixel(0, 0), Color(1, 0, 0, 1))
		assert_eq(__image.get_pixel(1, 0), Color(0, 0, 1, 1))


func test_frame_info_builds_image_from_grayscale_buffer() -> void:
	var __info: FrameInfo = FrameInfo.new(
		{"buffer": PackedByteArray([0, 255]), "width": 2, "height": 1, "output_format": 1}
	)
	var __image: Image = __info.get_image()
	assert_not_null(__image, "get_image() must return an image")
	if __image:
		assert_eq(__image.get_format(), Image.FORMAT_RGBA8, "grayscale frames must be converted to RGBA")
		assert_eq(__image.get_pixel(0, 0), Color(0, 0, 0, 1))
		assert_eq(__image.get_pixel(1, 0), Color(1, 1, 1, 1))


func test_frame_info_splits_yuv_raw_planes() -> void:
	# 3×3 luma, followed by 2×2 pairs of U and V bytes (dimensions are rounded up)
	var __luma: PackedByteArray = PackedByteArray([0, 1, 2, 3, 4, 5, 6, 7, 8])
	var __chroma: PackedByteArray = PackedByteArray([10, 20, 11, 21, 12, 22, 13, 23])
	var __info: FrameInfo = FrameInfo.new(
		{"buffer": __luma + __chroma, "width": 3, "height": 3, "output_format": FeedRequest.OutputFormat.YUV_RAW}
	)
	assert_eq(__info.get_uv_width(), 2)
	assert_eq(__info.get_uv_height(), 2)
	assert_eq(__info.get_y_plane(), __luma)
	assert_eq(__info.get_uv_plane(), __chroma)


func test_frame_info_builds_image_from_yuv_raw_luma() -> void:
	var __info: FrameInfo = FrameInfo.new(
		{"buffer": PackedByteArray([0, 255, 128, 128]), "width": 2, "height": 1, "output_format": 2}
	)
	assert_eq(__info.get_y_plane(), PackedByteArray([0, 255]))
	var __image: Image = __info.get_image()
	assert_not_null(__image, "get_image() must return an image")
	if __image:
		assert_eq(__image.get_size(), Vector2i(2, 1))
		assert_eq(__image.get_format(), Image.FORMAT_RGBA8, "raw YUV luma must be converted to RGBA")
		assert_eq(__image.get_pixel(0, 0), Color(0, 0, 0, 1))
		assert_eq(__image.get_pixel(1, 0), Color(1, 1, 1, 1))


func test_methods_forward_to_native_singleton() -> void:
	_use_fake_singleton()
	var __request: FeedRequest = _node.create_feed_request().set_camera_id("1")
	assert_true(_node.has_camera_permission(), "the native result must be returned")
	_node.request_camera_permission()
	_node.start(__request)
	_node.set_zoom(2.5)
	_node.set_flashlight(true)
	_node.set_flashlight(false)
	_node.stop()
	assert_eq(
		_fake.calls,
		[
			["has_camera_permission"],
			["request_camera_permission"],
			["start", __request.get_raw_data()],
			["set_zoom", 2.5],
			["set_flashlight", true],
			["set_flashlight", false],
			["stop"],
		]
	)


func test_get_all_cameras_wraps_native_dictionaries() -> void:
	_use_fake_singleton()
	_fake.cameras = [
		{"camera_id": "0", "is_front_facing": false, "output_sizes": [], "sensor_orientation": 90},
		{"camera_id": "1", "is_front_facing": true, "output_sizes": [], "sensor_orientation": 270},
	]
	var __cameras: Array[CameraInfo] = _node.get_all_cameras()
	assert_eq(__cameras.size(), 2)
	if __cameras.size() == 2:
		assert_eq(__cameras[0].get_camera_id(), "0")
		assert_true(__cameras[1].is_front_facing(), "the second camera is front facing")
		assert_eq(__cameras[1].get_sensor_orientation(), 270)


func test_native_signals_are_re_emitted() -> void:
	_use_fake_singleton()
	var __received: Array = []
	for __name: String in NATIVE_SIGNALS:
		_node.connect(__name, func(...a_args: Array) -> void: __received.append([__name, a_args]))
	_fake.camera_permission_granted.emit()
	_fake.camera_permission_denied.emit()
	_fake.frame_available.emit({"buffer": PackedByteArray([7]), "width": 1, "height": 1, "rotation": 180})
	_fake.zoom_changed.emit(3.5)
	assert_eq(__received.size(), NATIVE_SIGNALS.size(), "every native signal must be re-emitted")
	if __received.size() == NATIVE_SIGNALS.size():
		assert_eq(__received[0], ["camera_permission_granted", []])
		assert_eq(__received[1], ["camera_permission_denied", []])
		assert_eq(__received[2][0], "frame_available")
		var __frame: Variant = __received[2][1][0] if __received[2][1].size() == 1 else null
		assert_true(__frame is FrameInfo, "frame_available must pass a FrameInfo")
		if __frame is FrameInfo:
			assert_eq(__frame.get_buffer(), PackedByteArray([7]))
			assert_eq(__frame.get_rotation(), 180)
		assert_eq(__received[3], ["zoom_changed", [3.5]], "the applied zoom factor must be passed on")


func _add_node() -> void:
	tree.root.add_child(_node)
	await wait_frames()
	expect_warning("%s singleton not found on this platform!" % SINGLETON_NAME)


func _use_fake_singleton() -> void:
	_fake = FakeSingleton.new()
	_node._plugin_singleton = _fake
	_node._connect_signals()


func _signal_args(a_name: String) -> Array:
	for __signal in _node.get_signal_list():
		if __signal.name == a_name:
			return __signal.args
	return []
