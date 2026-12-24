<div align="center">

![](https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/demo/assets/native-camera-android.png) &nbsp;&nbsp;&nbsp;&nbsp;&nbsp; ![](https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/demo/assets/native-camera-ios.png)

</div>

<div align="center">
	<a href="https://github.com/godot-mobile-plugins/godot-native-camera"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-native-camera?label=Stars&style=plastic" height="40"/></a>
	<img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-native-camera?label=Latest%20Release&style=plastic" height="40"/>
	<img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-native-camera/latest/total?label=Downloads&style=plastic" height="40"/>
	<img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-native-camera/total?label=Total%20Downloads&style=plastic" height="40"/>
</div>

<br>

<table>
	<tr>
		<td width="99999" align="center">Development of this project is entirely funded by the community. <b><a href="https://github.com/sponsors/cengiz-pz">Consider donating to support!</a></b></td>
	</tr>
</table>

<br>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="24"> Godot Native Camera Plugin

A Godot plugin that provides a **unified camera capture interface** for **Android** and **iOS** using native platform APIs. It enables real‑time camera frame streaming directly into Godot with configurable resolution, rotation, frame skipping, horizontal/vertical mirroring, and a choice of RGBA, grayscale or raw YUV output.

**Key Features:**

* Unified GDScript API for Android and iOS
* Enumerate available cameras and their supported output sizes
* Start and stop native camera frame streaming
* Receive raw frame buffers or ready‑to‑use `Image` objects
* Configurable resolution, rotation, frame skipping, horizontal/vertical mirroring, output format (RGBA, grayscale or raw YUV), and post-capture scaling
* **Auto-upright orientation correction** — automatically rotates every frame to be upright as the device is tilted, without any manual rotation tracking in your game code
* Designed for real‑time use cases (CV, AR preprocessing, custom rendering)

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> Table of Contents

* [Installation](#installation)
* [Usage](#usage)
* [Signals](#signals)
* [Methods](#methods)
* [Classes](#classes)
* [Platform-Specific Notes](#platform-specific-notes)
* [Links](#links)
* [All Plugins](#all-plugins)
* [Credits](#credits)
* [Contributing](#contributing)

<a name="installation"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> Installation
_Before installing this plugin, make sure to uninstall any previous versions of the same plugin._

_If installing both Android and iOS versions of the plugin in the same project, then make sure that both versions use the same addon interface version._

There are 4 ways to install the `NativeCamera` plugin into your project:
- Through the GMP Menu (recommended)
- Manually by downloading archives from GitHub
- Through the Godot Asset Store, in Godot 4.7 and later
- Through the Godot Editor's AssetLib, in Godot 4.6 and earlier

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="18"> Installing via GMP Menu (recommended)
GMP Menu lists the versions of the plugin with the Godot versions they support, and installs the one you select.

Steps:
- install [GMP Menu](https://github.com/godot-mobile-plugins/gmp-menu) if it isn't in your project yet: download its archive from [GitHub](https://github.com/godot-mobile-plugins/gmp-menu/releases) or the [Godot Asset Store](https://store.godotengine.org/asset/cengiz/gmp-menu), and copy the contents of its `res` folder into your project's root directory
- enable `GMP Menu` via the `Plugins` tab of `Project->Project Settings...` menu, in the Godot Editor, if not enabled
- select `Native Camera Plugin` from `Godot Editor`'s `GMP` menu
- select desired plugin version and archive type (`Android`, `iOS` or `Multi`)
- click `Download` button
- once the download has completed, click `Install` button
- enable `NativeCamera` via the `Plugins` tab of `Project->Project Settings...` menu, in the Godot Editor

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="18"> Installing manually
Steps:
- download the Android, iOS or Multi (both platforms) archive of the release from [GitHub](https://github.com/godot-mobile-plugins/godot-native-camera/releases)
- unzip the release archive
- copy the contents of its `res` folder (`addons`, and `ios` in iOS and Multi archives) to your Godot project's root directory, merging them with any existing folders. Older archives have no `res` folder: copy their contents as they are.
- enable the plugin via the `Plugins` tab of `Project->Project Settings...` menu, in the Godot Editor

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="18"> Installing via Godot Asset Store
For Godot 4.7 and later.

Steps:
- search for `Native Camera` in the `Asset Store` tab of the Godot Editor and select the plugin
- select the Android, iOS or Multi version of the release, then click `Download` button
- on the installation dialog...
	- keep `Change Install Folder` setting pointing to your project's root directory
	- keep `Ignore asset root` checkbox checked
	- click `Install` button
- enable the plugin via the `Plugins` tab of `Project->Project Settings...` menu, in the Godot Editor

You can also download the archive from the plugin's [Asset Store page](https://store.godotengine.org/asset/cengiz/native-camera-plugin) and install it manually.

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="18"> Installing via AssetLib
For Godot 4.6 and earlier. AssetLib has v1.1.1 of the plugin, which supports Godot 4.6: [Android](https://godotengine.org/asset-library/asset/4675), [iOS](https://godotengine.org/asset-library/asset/4676). For other Godot versions, install the plugin via GMP Menu or manually.

Steps:
- search for `Native Camera` in the `AssetLib` tab of the Godot Editor and select the Android or iOS version of the plugin
- click `Download` button
- on the installation dialog...
	- keep `Change Install Folder` setting pointing to your project's root directory
	- keep `Ignore asset root` checkbox checked
	- click `Install` button
- enable the plugin via the `Plugins` tab of `Project->Project Settings...` menu, in the Godot Editor

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="18"> Installing both Android and iOS versions of the plugin in the same project
The `Multi` archive contains both versions. If you install the Android and iOS versions one after the other via the Asset Store or AssetLib, the installer may display a warning that states "_[x number of]_ files conflict with your project and won't be installed." You can ignore this warning since both versions use the same addon code.

<a name="usage"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> Usage

Add a `NativeCamera` node to your main scene or register it as an autoload (singleton).

Typical workflow:

1. Query available cameras using `get_cameras()`
2. Choose a camera and desired output size
3. Create a `FeedRequest` to configure the stream
4. Start the camera feed
5. Receive frames via signals

### Example

```gdscript
@onready var camera := $NativeCamera

func _ready():
	camera.camera_permission_granted.connect(_on_camera_permission_granted)
	camera.camera_permission_denied.connect(_on_camera_permission_denied)
	camera.frame_available.connect(_on_frame_available)
	camera.request_camera_permission()

func _on_camera_permission_granted() -> void:
	var cameras := camera.get_all_cameras()
	if cameras.is_empty():
		return

	var cam: CameraInfo = cameras[0]
	var request := FeedRequest.new()
		.set_camera_id(cam.get_camera_id())
		.set_width(1280)
		.set_height(720)
		.set_rotation(90)
		.set_output_format(FeedRequest.OutputFormat.RGBA)
		.set_mirror_horizontal(true)   # flip left-right (e.g. selfie camera preview)
		.set_mirror_vertical(false)
		.set_scale_width(640)          # downscale to 640×360 before emitting
		.set_scale_height(360)

	camera.start(request)

func _on_camera_permission_denied() -> void:
	push_error("Camera permission denied")

func _on_frame_available(frame: FrameInfo) -> void:
	var img := frame.get_image()
	# Use the image or raw buffer here
```

### Example with auto-upright

When `auto_upright` is enabled the plugin detects device orientation in real time and automatically applies the correct rotation to every frame. There is no need to set `rotation` manually or track orientation changes in your code.

```gdscript
@onready var camera := $NativeCamera

func _ready():
	camera.camera_permission_granted.connect(_on_camera_permission_granted)
	camera.frame_available.connect(_on_frame_available)
	camera.request_camera_permission()

func _on_camera_permission_granted() -> void:
	var cameras := camera.get_all_cameras()
	if cameras.is_empty():
		return

	var cam: CameraInfo = cameras[0]
	var request := FeedRequest.new()
		.set_camera_id(cam.get_camera_id())
		.set_width(1280)
		.set_height(720)
		.set_auto_upright(true)        # rotate frames automatically — no manual rotation needed

	camera.start(request)

func _on_frame_available(frame: FrameInfo) -> void:
	var img := frame.get_image()
	# img is always upright regardless of how the device is held
	# frame.get_rotation() reports the rotation that was applied
```

You can also set `auto_upright` through the Inspector by enabling the **Auto Upright** export property on the `NativeCamera` node and then calling `create_feed_request()`:

```gdscript
# In the Inspector, enable "Auto Upright" on the NativeCamera node, then:
var request := camera.create_feed_request()
camera.start(request)
```

### Example with zoom

Each camera reports its zoom range in `CameraInfo`. Call `set_zoom()` while the feed is running; the factor is clamped to the camera's range, and `zoom_changed` reports the factor that was applied:

```gdscript
func _ready():
	camera.zoom_changed.connect(_on_zoom_changed)

func start_zoomed(info: CameraInfo):
	camera.start(camera.create_feed_request().set_camera_id(info.get_camera_id()))
	# Zoom in halfway between the camera's minimum and maximum
	camera.set_zoom(lerpf(info.get_min_zoom(), info.get_max_zoom(), 0.5))

func _on_zoom_changed(factor: float):
	print("Zoom is now %.1fx" % factor)
```

Each feed starts at a zoom factor of `1.0`. Calling `set_zoom()` when no feed is running logs an error and has no effect.

### Example with flashlight

Check `CameraInfo.has_flash()` before turning the flashlight on; front cameras usually have no flash:

```gdscript
func start_with_flashlight(info: CameraInfo):
	camera.start(camera.create_feed_request().set_camera_id(info.get_camera_id()))
	if info.has_flash():
		camera.set_flashlight(true)
```

Each feed starts with the flashlight off, and stopping the feed turns it off. Calling `set_flashlight()` when no feed is running, or turning it on for a camera without a flash, logs an error and has no effect.

### Example with output formats

`FeedRequest.set_output_format()` selects the layout of each frame's buffer:

| `FeedRequest.OutputFormat` | Buffer layout | Size in bytes |
| :------------------------- | :------------ | :------------ |
| `RGBA` *(default)* | 4 bytes per pixel: red, green, blue, alpha | `width × height × 4` |
| `GRAYSCALE` | 1 byte per pixel: the camera's luma (Y) plane | `width × height` |
| `YUV_RAW` | NV12: the Y plane, then a half-resolution plane of interleaved U and V bytes | `width × height + ceil(width / 2) × ceil(height / 2) × 2` |

Grayscale and raw YUV frames skip the color conversion, so they are cheaper to produce. Raw YUV frames suit computer vision and custom shaders; `FrameInfo` splits them into planes:

```gdscript
func _ready():
	camera.start(camera.create_feed_request().set_output_format(FeedRequest.OutputFormat.YUV_RAW))

func _on_frame_available(info: FrameInfo):
	var y: PackedByteArray = info.get_y_plane()     # width × height luma bytes
	var uv: PackedByteArray = info.get_uv_plane()   # get_uv_width() × get_uv_height() U/V pairs
	var preview: Image = info.get_image()           # luma only, as an RGBA image
```

Rotation, mirroring and scaling are applied to each plane, so the planes stay aligned.

> **Migrating from `is_grayscale`:** the `is_grayscale` property, `FeedRequest.set_grayscale()` and `FrameInfo.is_grayscale()` were removed. Use `output_format`, `set_output_format(FeedRequest.OutputFormat.GRAYSCALE)` and `get_output_format() == FeedRequest.OutputFormat.GRAYSCALE` instead.

<a name="signals"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> Signals

Register listeners on the `NativeCamera` node:

* `camera_permission_granted()`

  * Emitted when camera permission is granted by the user

* `camera_permission_denied()`

  * Emitted when camera permission is denied by the user

* `frame_available(frame: FrameInfo)`

  * Emitted when a new camera frame is available

* `zoom_changed(factor: float)`

  * Emitted after `set_zoom()` has been applied, with the zoom factor that is now in effect (the requested factor clamped to the camera's zoom range)

<a name="methods"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> Methods

* `has_camera_permission() -> bool`

  * Returns whether camera permission has already been granted

* `request_camera_permission()`

  * Requests camera permission from the OS

* `get_all_cameras() -> Array[CameraInfo]`

  * Returns a list of available cameras

* `create_feed_request() -> FeedRequest`

  * Creates a `FeedRequest` pre-populated with the node's exported property values (`frame_width`, `frame_height`, `frames_to_skip`, `frame_rotation`, `output_format`, `mirror_horizontal`, `mirror_vertical`, `scale_width`, `scale_height`, `auto_upright`)

* `start(request: FeedRequest)`

  * Starts the camera feed with the given configuration

* `stop()`

  * Stops the active camera feed

* `set_zoom(factor: float)`

  * Sets the zoom factor of the running camera feed. The factor is clamped to the camera's `get_min_zoom()`–`get_max_zoom()` range, and the applied factor is reported with the `zoom_changed` signal. Each feed starts at `1.0`.

* `set_flashlight(on: bool)`

  * Turns the flashlight (torch) of the running camera feed on or off. Requires a camera with a flash (`CameraInfo.has_flash()`). Each feed starts with the flashlight off.

<a name="classes"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> Classes

This section documents the GDScript interface classes implemented and exposed by the plugin.

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="16"> CameraInfo

Encapsulates camera metadata provided by the mobile OS.

**Properties / Methods:**

* `get_camera_id() -> String`
* `is_front_facing() -> bool`
* `get_output_sizes() -> Array[FrameSize]`
* `get_sensor_orientation() -> int`
  * Returns the clockwise angle in degrees (`0`, `90`, `180`, or `270`) that the camera sensor image must be rotated to be upright when the device is held in its natural (portrait) orientation. This value is a fixed hardware property of the camera and does not change with device rotation. Defaults to `0` when the value is unavailable (e.g. on emulators). Useful when implementing custom frame processing that needs to account for sensor mounting angle independently of device orientation.
* `get_min_zoom() -> float`
  * Returns the smallest zoom factor the camera supports. This is `1.0` on most cameras, and can be lower (for example `0.5`) on Android devices whose camera has an ultra-wide lens. Defaults to `1.0` when the value is unavailable.
* `get_max_zoom() -> float`
  * Returns the largest zoom factor the camera supports. Defaults to `1.0` (no zoom) when the value is unavailable.
* `has_flash() -> bool`
  * Returns whether the camera has a flash that can be used as a flashlight. Defaults to `false` when the value is unavailable.

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="16"> FeedRequest

Defines configuration parameters for starting a camera feed.

**Configurable options:**

* Camera ID
* Output width and height
* Frames to skip (performance tuning)
* Rotation (degrees: 0, 90, 180, 270 — applied first; ignored when `auto_upright` is enabled)
* Output format (`output_format`) — `RGBA` (default), `GRAYSCALE` or `YUV_RAW`; see [Example with output formats](#example-with-output-formats)
* Horizontal mirror (`mirror_horizontal`) — flips the frame left-to-right after rotation
* Vertical mirror (`mirror_vertical`) — flips the frame top-to-bottom after rotation
* Scale width and height (`scale_width`, `scale_height`) — resizes the pixel buffer to the given dimensions as the final post-processing step (after rotation and mirroring); both must be non-zero for scaling to take effect; defaults to 0 (disabled)
* **Auto-upright** (`auto_upright`) — when enabled, the plugin detects the current device orientation on every frame and automatically computes and applies the rotation needed to keep the image upright; the manual `rotation` value is ignored while this flag is active; defaults to `false`

Both mirror flags default to `false` and can be combined independently with any rotation value. Mirroring is applied as a post-processing step after rotation on both Android and iOS, so the axis labels always refer to the final upright image.

Scaling is applied after mirroring and uses nearest-neighbour interpolation, making it suitable for real-time use cases such as downscaling before CV inference. Setting either `scale_width` or `scale_height` to 0 disables scaling entirely.

When `auto_upright` is active, `FrameInfo.get_rotation()` reports the rotation that was actually applied to that frame, which changes dynamically as the device is tilted. This value can be used for diagnostics or to inform downstream processing.

Supports fluent chaining via setter methods.

**Setter methods:**

* `set_camera_id(value: String) -> FeedRequest`
* `set_width(value: int) -> FeedRequest`
* `set_height(value: int) -> FeedRequest`
* `set_frames_to_skip(value: int) -> FeedRequest`
* `set_rotation(value: int) -> FeedRequest`
* `set_output_format(value: FeedRequest.OutputFormat) -> FeedRequest`
* `set_mirror_horizontal(value: bool) -> FeedRequest`
* `set_mirror_vertical(value: bool) -> FeedRequest`
* `set_scale_width(value: int) -> FeedRequest`
* `set_scale_height(value: int) -> FeedRequest`
* `set_auto_upright(value: bool) -> FeedRequest`

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="16"> FrameInfo

Represents a single captured frame.

**Accessors:**

* `get_buffer() -> PackedByteArray`
* `get_width() -> int`
* `get_height() -> int`
* `get_rotation() -> int`
* `get_output_format() -> FeedRequest.OutputFormat`
* `get_y_plane() -> PackedByteArray` — the luma plane of grayscale and raw YUV frames; empty for RGBA frames
* `get_uv_plane() -> PackedByteArray` — the interleaved U/V plane of raw YUV frames; empty otherwise
* `get_uv_width() -> int` / `get_uv_height() -> int` — the size of the U/V plane, in pairs
* `get_image() -> Image` — RGBA frames as is; grayscale frames and the luma of raw YUV frames converted to RGBA

### <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="16"> FrameSize

Represents a supported camera output resolution.

**Accessors:**

* `get_width() -> int`
* `get_height() -> int`
* `get_raw_data() -> Dictionary`

<a name="platform-specific-notes"></a>

## <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> Platform-Specific Notes

### Android

* Ensure Android export templates are installed
* Enable Gradle build in export settings
* Camera permission is required at runtime
* The **"Two-Strike" Rule**: Starting in Android 11, if a user taps "Deny" for a specific permission more than once during the app's lifetime on the device, the system will no longer show the dialog for future requests. Once this two-strike threshold is reached, any subsequent calls to request the permission will immediately be denied without showing any dialogs.

**Auto-upright on Android:**

When `auto_upright` is enabled the plugin reads the camera's `SENSOR_ORIENTATION` value (0, 90, 180, or 270°) from `CameraCharacteristics` once when the camera opens, and reads the live device rotation from `Display.getRotation()` on every processed frame. The required rotation is computed using the standard Camera2 formula:

| Camera type | Formula |
| :---------- | :------ |
| Back-facing | `(sensorOrientation − deviceDegrees + 360) % 360` |
| Front-facing | `(sensorOrientation + deviceDegrees + 360) % 360` |

Front cameras use addition rather than subtraction because their sensor image is horizontally mirrored, so the sensor and device rotations reinforce each other.

**Zoom on Android:**

On Android 11 (API 30) and later, the zoom range comes from `CONTROL_ZOOM_RATIO_RANGE` and zoom is applied with `CONTROL_ZOOM_RATIO`. On older versions, the range is `1.0` to `SCALER_AVAILABLE_MAX_DIGITAL_ZOOM`, and zoom is applied by cropping the center of the sensor with `SCALER_CROP_REGION`.

**Flashlight on Android:**

`has_flash()` comes from `FLASH_INFO_AVAILABLE`, and the flashlight is turned on by setting `FLASH_MODE` to `FLASH_MODE_TORCH` in the camera feed's capture request.

**Output formats on Android:**

Frames are captured as `YUV_420_888`. `GRAYSCALE` copies the Y plane, `YUV_RAW` also interleaves the U and V planes into NV12, and `RGBA` converts from YUV.

**Troubleshooting:**

* Logs (Linux/macOS): `adb logcat | grep godot`
* Logs (Windows): `adb.exe logcat | select-string "godot"`

Helpful resources:

* Godot Android export documentation
* Android Studio & ADB documentation

### iOS

* Follow Godot's iOS export instructions
* Camera permission must be declared in the generated Xcode project
* Use Xcode console logs for debugging

**Auto-upright on iOS:**

When `auto_upright` is enabled the plugin subscribes to `UIDevice.orientationDidChangeNotification` (started and stopped alongside the camera session) and caches the most recently observed `UIDeviceOrientation`. On every processed frame it maps that orientation to the rotation degrees needed to make the raw sensor buffer upright:

| `UIDeviceOrientation` | Back camera | Front camera |
| :-------------------- | :---------- | :----------- |
| `.portrait` | 90° | 90° |
| `.portraitUpsideDown` | 270° | 270° |
| `.landscapeLeft` *(top points left)* | 0° | 180° |
| `.landscapeRight` *(top points right)* | 180° | 0° |
| `.faceUp` / `.faceDown` / `.unknown` | 90° *(portrait fallback)* | 90° *(portrait fallback)* |

Front and back cameras produce mirrored values in the landscape cases because the front sensor image is horizontally flipped relative to the back sensor. Portrait orientations are the same for both camera types because the mirror axis does not interact with a 90°/270° rotation.

**Zoom on iOS:**

The zoom range comes from the capture device's `minAvailableVideoZoomFactor` and `maxAvailableVideoZoomFactor`, and zoom is applied by setting `videoZoomFactor`.

**Flashlight on iOS:**

`has_flash()` comes from the capture device's `hasTorch`, and the flashlight is turned on by setting `torchMode` to `.on`.

**Output formats on iOS:**

`RGBA` frames are captured as `kCVPixelFormatType_32BGRA` and reordered to RGBA. `GRAYSCALE` and `YUV_RAW` frames are captured as bi-planar YUV 4:2:0 (`kCVPixelFormatType_420YpCbCr8BiPlanarFullRange`, or the video-range variant where full range is unavailable), which is already NV12.

<br>

<a name="links"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="24"> Links

* [AssetLib Entry Android](https://godotengine.org/asset-library/asset/4675)
* [AssetLib Entry iOS](https://godotengine.org/asset-library/asset/4676)

<br>

<a name="all-plugins"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="24"> All Plugins

| ✦ | Plugin | Android | iOS | Latest Release | Downloads | Stars |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-admob/main/addon/src/main/icon.png" width="20"> | [Admob](https://github.com/godot-mobile-plugins/godot-admob) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-admob/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-admob?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-admob?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-admob/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-admob/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-admob/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-admob?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-connection-state/main/addon/src/main/icon.png" width="20"> | [Connection State](https://github.com/godot-mobile-plugins/godot-connection-state) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-connection-state/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-connection-state?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-connection-state?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-connection-state/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-connection-state/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-connection-state/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-connection-state?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-deeplink/main/addon/src/main/icon.png" width="20"> | [Deeplink](https://github.com/godot-mobile-plugins/godot-deeplink) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-deeplink/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-deeplink?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-deeplink?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-deeplink/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-deeplink/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-deeplink/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-deeplink?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-firebase/main/addon/src/main/icon.png" width="20"> | [Firebase](https://github.com/godot-mobile-plugins/godot-firebase) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-firebase/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-firebase?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-firebase?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-firebase/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-firebase/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-firebase/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-firebase?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-inapp-review/main/addon/src/main/icon.png" width="20"> | [In-App Review](https://github.com/godot-mobile-plugins/godot-inapp-review) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-inapp-review/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-inapp-review?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-inapp-review?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-inapp-review/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-inapp-review/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-inapp-review/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-inapp-review?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="20"> | [Native Camera](https://github.com/godot-mobile-plugins/godot-native-camera) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-native-camera/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-native-camera?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-native-camera?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-native-camera/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-native-camera/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-native-camera/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-native-camera?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-notification-scheduler/main/addon/src/main/icon.png" width="20"> | [Notification Scheduler](https://github.com/godot-mobile-plugins/godot-notification-scheduler) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-notification-scheduler/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-notification-scheduler?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-notification-scheduler?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-notification-scheduler/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-notification-scheduler/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-notification-scheduler/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-notification-scheduler?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-oauth2/main/addon/src/main/icon.png" width="20"> | [OAuth 2.0](https://github.com/godot-mobile-plugins/godot-oauth2) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-oauth2/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-oauth2?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-oauth2?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-oauth2/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-oauth2/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-oauth2/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-oauth2?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-qr/main/addon/src/main/icon.png" width="20"> | [QR](https://github.com/godot-mobile-plugins/godot-qr) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-qr/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-qr?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-qr?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-qr/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-qr/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-qr/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-qr?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-share/main/addon/src/main/icon.png" width="20"> | [Share](https://github.com/godot-mobile-plugins/godot-share) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-share/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-share?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-share?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-share/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-share/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-share/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-share?style=plastic&label=%20" /></a> |
| <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-vision/main/addon/src/main/icon.png" width="20"> | [Vision](https://github.com/godot-mobile-plugins/godot-vision) | ✅ | ✅ | <a href="https://github.com/godot-mobile-plugins/godot-vision/releases"><img src="https://img.shields.io/github/release-date/godot-mobile-plugins/godot-vision?label=%20" /><img src="https://img.shields.io/github/v/release/godot-mobile-plugins/godot-vision?label=%20" hspace="4" /></a> | <a href="#"><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-vision/latest/total?label=latest" /><img src="https://img.shields.io/github/downloads/godot-mobile-plugins/godot-vision/total?label=total" hspace="4" /></a> | <a href="https://github.com/godot-mobile-plugins/godot-vision/stargazers"><img src="https://img.shields.io/github/stars/godot-mobile-plugins/godot-vision?style=plastic&label=%20" /></a> |

<br>

<a name="credits"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="24"> Credits

Developed by [Cengiz](https://github.com/cengiz-pz)

Based on [Godot Mobile Plugin Template v9](https://github.com/godot-mobile-plugins/godot-plugin-template/tree/v9)

Original repository: [Godot Native Camera Plugin](https://github.com/godot-mobile-plugins/godot-native-camera)

<br>

<a name="contributing"></a>

# <img src="https://raw.githubusercontent.com/godot-mobile-plugins/godot-native-camera/main/addon/src/main/icon.png" width="24"> Contributing

Contributions are welcome. Please see the [contributing guide](https://github.com/godot-mobile-plugins/godot-native-camera?tab=contributing-ov-file) in the repository for details.

<br>

# 💖 Support the Project

If this plugin has helped you, consider supporting its development! Every bit of support helps keep the plugin updated and bug-free.

| ✦ | Ways to Help | How to do it |
| :--- | :--- | :--- |
|✨⭐| **Spread the Word** | [Star this repo](https://github.com/godot-mobile-plugins/godot-native-camera/stargazers) to help others find it. |
|💡✨| **Give Feedback** | [Open an issue](https://github.com/godot-mobile-plugins/godot-native-camera/issues) or [suggest a feature](https://github.com/godot-mobile-plugins/godot-native-camera/issues/new). |
|🧩| **Contribute** | [Submit a PR](https://github.com/godot-mobile-plugins/godot-native-camera?tab=contributing-ov-file) to help improve the codebase. |
|❤️| **Buy a Coffee** | Support the maintainers on GitHub Sponsors or other platforms. |

<br>

## ⭐ Star History

[![Star History Chart](https://api.star-history.com/svg?repos=godot-mobile-plugins/godot-native-camera&type=date&theme=dark&legend=top-left)](https://www.star-history.com/?repos=godot-mobile-plugins%2Fgodot-native-camera&type=date&theme=dark&legend=top-left)
