//
// © 2026-present https://github.com/cengiz-pz
//

#import "native_camera_plugin.h"

#import "camera_info_wrapper.h"
#import "frame_info_wrapper.h"
#import "frame_request.h"
#import "native_camera_logger.h"
#import "native_camera_plugin-Swift.h"

const String CAMERA_PERMISSION_GRANTED_SIGNAL = "camera_permission_granted";
const String CAMERA_PERMISSION_DENIED_SIGNAL = "camera_permission_denied";
const String FRAME_AVAILABLE_SIGNAL = "frame_available";
const String ZOOM_CHANGED_SIGNAL = "zoom_changed";

NativeCameraPlugin *NativeCameraPlugin::instance = NULL;
static NativeCamera *swiftCamera = nil;

void NativeCameraPlugin::_bind_methods() {
	ClassDB::bind_method(D_METHOD("has_camera_permission"), &NativeCameraPlugin::has_camera_permission);
	ClassDB::bind_method(D_METHOD("request_camera_permission"), &NativeCameraPlugin::request_camera_permission);
	ClassDB::bind_method(D_METHOD("get_all_cameras"), &NativeCameraPlugin::get_all_cameras);
	ClassDB::bind_method(D_METHOD("start", "request"), &NativeCameraPlugin::start);
	ClassDB::bind_method(D_METHOD("stop"), &NativeCameraPlugin::stop);
	ClassDB::bind_method(D_METHOD("set_zoom", "factor"), &NativeCameraPlugin::set_zoom);
	ClassDB::bind_method(D_METHOD("set_flashlight", "on"), &NativeCameraPlugin::set_flashlight);

	ADD_SIGNAL(MethodInfo(CAMERA_PERMISSION_GRANTED_SIGNAL));
	ADD_SIGNAL(MethodInfo(CAMERA_PERMISSION_DENIED_SIGNAL));
	ADD_SIGNAL(MethodInfo(FRAME_AVAILABLE_SIGNAL, PropertyInfo(Variant::DICTIONARY, "frame_info")));
	ADD_SIGNAL(MethodInfo(ZOOM_CHANGED_SIGNAL, PropertyInfo(Variant::FLOAT, "factor")));
}

bool NativeCameraPlugin::has_camera_permission() {
	return [NativeCamera hasPermission];
}

void NativeCameraPlugin::request_camera_permission() {
	[swiftCamera requestPermission];
}

Array NativeCameraPlugin::get_all_cameras() {
	NSArray<CameraInfo *> *cameras = [swiftCamera getCameras];
	Array godotArray;

	for (CameraInfo *cam in cameras) {
		CameraInfoWrapper *wrapper = [[CameraInfoWrapper alloc] initWithCameraInfo:cam];
		godotArray.append([wrapper buildRawData]);
	}
	return godotArray;
}

void NativeCameraPlugin::start(Dictionary requestDict) {
	// Pass the memory address of the C++ Dictionary to the wrapper
	FrameRequest *req = [[FrameRequest alloc] initWithRawData:&requestDict];

	// Start the Swift camera by passing the FrameRequest object
	[swiftCamera startWithRequest:req];
}

void NativeCameraPlugin::stop() {
	[swiftCamera stop];
}

void NativeCameraPlugin::set_zoom(double factor) {
	[swiftCamera setZoom:factor];
}

void NativeCameraPlugin::set_flashlight(bool on) {
	[swiftCamera setFlashlight:on];
}

NativeCameraPlugin::NativeCameraPlugin() {
	ERR_FAIL_COND(instance != NULL);
	instance = this;

	if (swiftCamera == nil) {
		swiftCamera = [[NativeCamera alloc] init];

		// Setup Swift callbacks
		swiftCamera.onFrameAvailable = ^(FrameInfo *info) {
			FrameInfoWrapper *wrapper = [[FrameInfoWrapper alloc] initWithFrameInfo:info];
			instance->emit_signal(FRAME_AVAILABLE_SIGNAL, [wrapper buildRawData]);
		};

		swiftCamera.onPermissionResult = ^(BOOL granted) {
			instance->emit_signal(granted ? CAMERA_PERMISSION_GRANTED_SIGNAL : CAMERA_PERMISSION_DENIED_SIGNAL);
		};

		swiftCamera.onZoomChanged = ^(double factor) {
			instance->emit_signal(ZOOM_CHANGED_SIGNAL, factor);
		};

		swiftCamera.onError = ^(NSString *message) {
			os_log_error(native_camera_log, "%{public}@", message);
		};
	}
}

NativeCameraPlugin::~NativeCameraPlugin() {
	if (instance == this) {
		[swiftCamera stop];
		instance = nullptr;
	}
}
