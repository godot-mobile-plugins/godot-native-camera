#
# © 2026-present https://github.com/cengiz-pz
#

extends Node

@onready var camera_node: NativeCamera = $NativeCamera
@onready var facing_label: Label = %FacingValueLabel
@onready var camera_texture_rect: TextureRect = %CameraTextureRect
@onready var cameras_option_button: OptionButton = %CamerasOB
@onready var rotation_slider: HSlider = %RotationHBC/RotationHSlider
@onready var rotation_label: Label = %RotationHBC/ValueLabel
@onready var auto_upright_cb: CheckButton = %AutoUprightCB
@onready var output_format_option_button: OptionButton = %OutputFormatOB
@onready var horizontal_mirror_cb: CheckButton = %HorizontalMirrorCB
@onready var vertical_mirror_cb: CheckButton = %VerticalMirrorCB
@onready var frame_skip_slider: HSlider = %FrameSkipHBC/SkipHSlider
@onready var frame_skip_label: Label = %FrameSkipHBC/ValueLabel
@onready var zoom_slider: HSlider = %ZoomHBC/ZoomHSlider
@onready var zoom_label: Label = %ZoomHBC/ValueLabel
@onready var flashlight_cb: CheckButton = %FlashlightCB
@onready var request_permission_button := %PermissionButton as Button
@onready var get_cameras_button := %GetButton as Button
@onready var start_camera_button := %StartButton as Button
@onready var stop_camera_button := %StopButton as Button
@onready var _label := %RichTextLabel as RichTextLabel
@onready var _android_texture_rect := %AndroidTextureRect as TextureRect
@onready var _ios_texture_rect := %iOSTextureRect as TextureRect

var _cameras: Dictionary[String, CameraInfo]
var _camera_texture: ImageTexture = null

var _active_texture_rect: TextureRect
var _is_feed_running: bool = false
var _selected_camera_has_flash: bool = false


func _ready() -> void:
	for __format_name: String in FeedRequest.OutputFormat.keys():
		output_format_option_button.add_item(__format_name, FeedRequest.OutputFormat[__format_name])
	output_format_option_button.select(output_format_option_button.get_item_index(FeedRequest.DEFAULT_OUTPUT_FORMAT))

	if OS.has_feature("ios"):
		_android_texture_rect.hide()
		_active_texture_rect = _ios_texture_rect
	else:
		_ios_texture_rect.hide()
		_active_texture_rect = _android_texture_rect

	if camera_node.has_camera_permission():
		get_cameras_button.disabled = false
	else:
		request_permission_button.disabled = false


func _on_permission_button_pressed() -> void:
	request_permission_button.disabled = true
	camera_node.request_camera_permission()


func _on_get_button_pressed() -> void:
	var __cameras_array = camera_node.get_all_cameras()
	for __camera_info in __cameras_array:
		_cameras[__camera_info.get_camera_id()] = __camera_info
		_print_to_screen(
			(
				"Camera %s: front-facing?=%s, sensorOrientation=%d, zoom=%.1fx-%.1fx, flash?=%s"
				% [
					__camera_info.get_camera_id(),
					str(__camera_info.is_front_facing()),
					__camera_info.get_sensor_orientation(),
					__camera_info.get_min_zoom(),
					__camera_info.get_max_zoom(),
					str(__camera_info.has_flash())
				]
			)
		)
		_print_to_screen("Available output sizes:")
		for __size: FrameSize in __camera_info.get_output_sizes():
			_print_to_screen("[%d,%d]" % [__size.get_width(), __size.get_height()])
		cameras_option_button.add_item(__camera_info.get_camera_id())

	if not __cameras_array.is_empty():
		_update_selected_camera_info(cameras_option_button.get_item_text(0))

	if not _cameras.is_empty():
		start_camera_button.disabled = false
		stop_camera_button.disabled = false


func _on_cameras_ob_item_selected(index: int) -> void:
	_update_selected_camera_info(cameras_option_button.get_item_text(index))


func _update_selected_camera_info(camera_id: String) -> void:
	if _cameras.has(camera_id):
		var __selected_camera: CameraInfo = _cameras[camera_id]
		if __selected_camera.is_front_facing():
			facing_label.text = "FRONT"
		else:
			facing_label.text = "BACK"
		zoom_slider.min_value = __selected_camera.get_min_zoom()
		zoom_slider.max_value = __selected_camera.get_max_zoom()
		_reset_zoom_slider()
		_selected_camera_has_flash = __selected_camera.has_flash()
		_update_flashlight_button()
	else:
		_print_to_screen("Camera %d not found" % camera_id, true)


func _on_rotation_h_slider_value_changed(value: float) -> void:
	rotation_label.text = str(int(value))


func _on_skip_h_slider_value_changed(value: float) -> void:
	frame_skip_label.text = str(int(value))


func _on_zoom_h_slider_value_changed(value: float) -> void:
	if _is_feed_running:
		camera_node.set_zoom(value)


func _on_flashlight_cb_toggled(toggled_on: bool) -> void:
	if _is_feed_running:
		camera_node.set_flashlight(toggled_on)
		_print_to_screen("Flashlight %s" % ("on" if toggled_on else "off"))


func _update_flashlight_button() -> void:
	# Each feed starts with the flashlight off
	flashlight_cb.set_pressed_no_signal(false)
	flashlight_cb.disabled = not (_is_feed_running and _selected_camera_has_flash)


func _reset_zoom_slider() -> void:
	# Each feed starts at a zoom factor of 1.0
	zoom_slider.set_value_no_signal(clampf(1.0, zoom_slider.min_value, zoom_slider.max_value))
	zoom_label.text = "%.1fx" % zoom_slider.value


func _on_start_button_pressed() -> void:
	var __camera_id: String = cameras_option_button.get_item_text(cameras_option_button.get_selected_id())
	camera_node.start(
		(
			camera_node
			. create_feed_request()
			. set_camera_id(__camera_id)
			. set_frames_to_skip(int(frame_skip_slider.value))
			. set_rotation(int(rotation_slider.value))
			. set_auto_upright(auto_upright_cb.button_pressed)
			. set_output_format(output_format_option_button.get_selected_id() as FeedRequest.OutputFormat)
			. set_mirror_horizontal(horizontal_mirror_cb.button_pressed)
			. set_mirror_vertical(vertical_mirror_cb.button_pressed)
		)
	)
	_is_feed_running = true
	_reset_zoom_slider()
	zoom_slider.editable = true
	_update_flashlight_button()
	_print_to_screen(
		(
			"Camera started [id: %s, rot: %.1f, format: %s]"
			% [
				__camera_id,
				rotation_slider.value,
				output_format_option_button.get_item_text(output_format_option_button.selected)
			]
		)
	)


func _on_stop_button_pressed() -> void:
	camera_node.stop()
	_is_feed_running = false
	zoom_slider.editable = false
	_update_flashlight_button()
	# Clear the texture visually so we know it stopped
	camera_texture_rect.texture = null
	_camera_texture = null
	_print_to_screen("Camera stopped")


func _on_native_camera_frame_available(a_info: FrameInfo) -> void:
	var image: Image = a_info.get_image()
	if image.is_empty():
		_print_to_screen("Received empty image!", true)
		return

	# Force execution on main thread
	call_deferred("_update_texture", image)


func _on_native_camera_zoom_changed(a_factor: float) -> void:
	zoom_label.text = "%.1fx" % a_factor
	_print_to_screen("Zoom changed to %.2fx" % a_factor)


func _on_native_camera_camera_permission_granted() -> void:
	_print_to_screen("Camera permission granted")
	get_cameras_button.disabled = false


func _on_native_camera_camera_permission_denied() -> void:
	_print_to_screen("Camera permission denied")
	request_permission_button.disabled = false


func _update_texture(image: Image) -> void:
	if _camera_texture == null:
		_camera_texture = ImageTexture.create_from_image(image)
		camera_texture_rect.texture = _camera_texture
	else:
		_camera_texture.update(image)


func _print_to_screen(a_message: String, a_is_error: bool = false) -> void:
	if a_is_error:
		_label.push_color(Color.CRIMSON)

	_label.add_text("%s\n\n" % a_message)

	if a_is_error:
		_label.pop()
		printerr("Demo app:: " + a_message)
	else:
		print("Demo app:: " + a_message)

	_label.scroll_to_line(_label.get_line_count() - 1)
