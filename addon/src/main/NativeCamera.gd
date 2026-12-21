#
# © 2026-present https://github.com/cengiz-pz
#

@tool
@icon("icon.png")
class_name NativeCamera extends Node

signal camera_permission_granted
signal camera_permission_denied
signal frame_available(a_info: FrameInfo)
signal zoom_changed(a_factor: float)

const PLUGIN_SINGLETON_NAME: String = "@pluginName@"

## Width of the requested camera frame in pixels.
@export var frame_width: int = FeedRequest.DEFAULT_WIDTH

## Height of the requested camera frame in pixels.
@export var frame_height: int = FeedRequest.DEFAULT_HEIGHT

## The number of frames to skip before emitting next frame. If conducting heaving processing of each frame,
## then increase this value to improve perfomance.
@export var frames_to_skip: int = FeedRequest.DEFAULT_FRAMES_TO_SKIP

## The rotation to be applied to the frame in degrees. Valid values are 0, 90, 180, and 270.
## Ignored when [member auto_upright] is enabled.
@export var frame_rotation: int = FeedRequest.DEFAULT_ROTATION

## Pixel format of the emitted frames: RGBA, grayscale (luma) or raw YUV (NV12).
@export var output_format: FeedRequest.OutputFormat = FeedRequest.DEFAULT_OUTPUT_FORMAT

## Whether the emitted frames should be flipped horizontally (left-right mirror).
@export var mirror_horizontal: bool = false

## Whether the emitted frames should be flipped vertically (top-bottom mirror).
@export var mirror_vertical: bool = false

## Target width (pixels) to scale the frame buffer to after rotation and mirroring.
## Set to 0 (default) to disable scaling. Both scale_width and scale_height must be
## non-zero for scaling to take effect.
@export var scale_width: int = FeedRequest.DEFAULT_SCALE_WIDTH

## Target height (pixels) to scale the frame buffer to after rotation and mirroring.
## Set to 0 (default) to disable scaling. Both scale_width and scale_height must be
## non-zero for scaling to take effect.
@export var scale_height: int = FeedRequest.DEFAULT_SCALE_HEIGHT

## When enabled, each frame is automatically rotated to be upright by combining
## the camera sensor orientation with the current device orientation.
## When active, [member frame_rotation] is ignored.
@export var auto_upright: bool = FeedRequest.DEFAULT_AUTO_UPRIGHT

var _plugin_singleton: Object


func _ready() -> void:
	_update_plugin()


func _notification(a_what: int) -> void:
	if a_what == NOTIFICATION_APPLICATION_RESUMED:
		_update_plugin()


func _update_plugin() -> void:
	if _plugin_singleton == null:
		if Engine.has_singleton(PLUGIN_SINGLETON_NAME):
			_plugin_singleton = Engine.get_singleton(PLUGIN_SINGLETON_NAME)
			_connect_signals()
		elif OS.has_feature("editor_runtime"):
			# Run from the Godot editor: the mobile plugin can't be present, so only warn
			GmpLogger.log_warn("%s singleton not found on this platform!" % PLUGIN_SINGLETON_NAME)
		elif not OS.has_feature("editor"):
			GmpLogger.log_error("%s singleton not found on this platform!" % PLUGIN_SINGLETON_NAME)


func _connect_signals() -> void:
	_plugin_singleton.connect("camera_permission_granted", _on_camera_permission_granted)
	_plugin_singleton.connect("camera_permission_denied", _on_camera_permission_denied)
	_plugin_singleton.connect("frame_available", _on_frame_available)
	_plugin_singleton.connect("zoom_changed", _on_zoom_changed)


func has_camera_permission() -> bool:
	var __result: bool = false

	if _plugin_singleton:
		__result = _plugin_singleton.has_camera_permission()
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)

	return __result


func request_camera_permission() -> void:
	if _plugin_singleton:
		_plugin_singleton.request_camera_permission()
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)


func get_all_cameras() -> Array[CameraInfo]:
	var __result: Array[CameraInfo] = []

	if _plugin_singleton:
		var __cameras = _plugin_singleton.get_all_cameras()

		for __camera_dict in __cameras:
			__result.append(CameraInfo.new(__camera_dict))
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)

	return __result


func create_feed_request() -> FeedRequest:
	return (
		FeedRequest
		. new()
		. set_width(frame_width)
		. set_height(frame_height)
		. set_frames_to_skip(frames_to_skip)
		. set_rotation(frame_rotation)
		. set_output_format(output_format)
		. set_mirror_horizontal(mirror_horizontal)
		. set_mirror_vertical(mirror_vertical)
		. set_scale_width(scale_width)
		. set_scale_height(scale_height)
		. set_auto_upright(auto_upright)
	)


func start(a_request: FeedRequest) -> void:
	if _plugin_singleton:
		_plugin_singleton.start(a_request.get_raw_data())
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)


func stop() -> void:
	if _plugin_singleton:
		_plugin_singleton.stop()
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)


## Sets the zoom factor of the running camera feed. The factor is clamped to the camera's
## [method CameraInfo.get_min_zoom] and [method CameraInfo.get_max_zoom], and the applied value
## is reported by the [signal zoom_changed] signal. Each feed starts at a zoom factor of 1.0.
func set_zoom(a_factor: float) -> void:
	if _plugin_singleton:
		_plugin_singleton.set_zoom(a_factor)
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)


## Turns the flashlight (torch) of the running camera feed on or off. Has no effect on cameras
## without a flash; see [method CameraInfo.has_flash]. Each feed starts with the flashlight off.
func set_flashlight(a_on: bool) -> void:
	if _plugin_singleton:
		_plugin_singleton.set_flashlight(a_on)
	else:
		GmpLogger.log_error("%s plugin not initialized" % PLUGIN_SINGLETON_NAME)


func _on_camera_permission_granted() -> void:
	camera_permission_granted.emit()


func _on_camera_permission_denied() -> void:
	camera_permission_denied.emit()


func _on_frame_available(a_dict: Dictionary) -> void:
	frame_available.emit(FrameInfo.new(a_dict))


func _on_zoom_changed(a_factor: float) -> void:
	zoom_changed.emit(a_factor)
