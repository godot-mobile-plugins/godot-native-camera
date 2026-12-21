//
// © 2026-present https://github.com/cengiz-pz
//

#ifndef native_camera_plugin_h
#define native_camera_plugin_h

#import <Foundation/Foundation.h>

#include "core/object/class_db.h"
#include "core/object/object.h"

@class NativeCamera;

extern const String CAMERA_PERMISSION_GRANTED_SIGNAL;
extern const String CAMERA_PERMISSION_DENIED_SIGNAL;
extern const String FRAME_AVAILABLE_SIGNAL;
extern const String ZOOM_CHANGED_SIGNAL;

// Notes for plugin authors targeting Godot 4.8+:
// - GDCLASS types are no longer copy-assignable (the macro deletes operator=).
//   Keep engine objects behind pointers, as this singleton does; never assign one
//   Object-derived instance to another.
// - The memdelete_notnull() macro was removed. memdelete() now ignores nullptr,
//   so guard with a plain null check or call memdelete() directly.
class NativeCameraPlugin : public Object {
	GDCLASS(NativeCameraPlugin, Object);

private:
	static NativeCameraPlugin *instance; // Singleton instance

	static void _bind_methods();

public:
	bool has_camera_permission();
	void request_camera_permission();
	Array get_all_cameras();
	void start(Dictionary requestDict);
	void stop();
	void set_zoom(double factor);
	void set_flashlight(bool on);

	NativeCameraPlugin();
	~NativeCameraPlugin();
};

#endif /* native_camera_plugin_h */
