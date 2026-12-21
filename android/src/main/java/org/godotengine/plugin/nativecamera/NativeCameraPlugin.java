//
// © 2026-present https://github.com/cengiz-pz
//

package org.godotengine.plugin.nativecamera;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.pm.PackageManager;
import android.graphics.ImageFormat;
import android.graphics.Rect;
import android.hardware.camera2.CameraAccessException;
import android.hardware.camera2.CameraCaptureSession;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CameraDevice;
import android.hardware.camera2.CameraManager;
import android.hardware.camera2.CaptureRequest;
import android.hardware.camera2.params.SessionConfiguration;
import android.hardware.camera2.params.OutputConfiguration;
import android.media.Image;
import android.media.ImageReader;
import android.os.Build;
import android.os.Handler;
import android.os.HandlerThread;
import android.util.Log;
import android.view.Surface;
import android.view.WindowManager;

import androidx.core.app.ActivityCompat;
import androidx.core.content.ContextCompat;

import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.Executor;

import org.godotengine.godot.Godot;
import org.godotengine.godot.Dictionary;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import org.godotengine.plugin.nativecamera.model.CameraInfo;
import org.godotengine.plugin.nativecamera.model.FeedRequest;
import org.godotengine.plugin.nativecamera.model.FrameInfo;
import org.godotengine.plugin.nativecamera.model.OutputFormat;
import org.godotengine.plugin.nativecamera.model.ZoomRange;


/**
 * Godot Android plugin entry point.
 *
 * <p>Notes for plugin authors targeting Godot 4.8+:
 * <ul>
 *   <li>Lifecycle: {@code onMainCreate}, {@code onMain*} and the activity callbacks run on the
 *       host (UI) thread; {@code onGodotSetupCompleted}, {@code onGodotMainLoopStarted} and
 *       {@code onGodotTerminating} run on the render thread. Use {@code runOnHostThread} /
 *       {@code runOnRenderThread} to switch.</li>
 *   <li>{@code Godot.alert()} (and {@code OS.alert()} from GDScript) now blocks the render thread
 *       until the dialog is dismissed. Do not call it from the render thread, and expect frame
 *       rendering to pause while it is shown.</li>
 *   <li>Remote dependencies returned by the editor plugin's {@code _get_android_dependencies()}
 *       are resolved inside the export project's {@code fusedDepsLib} module
 *       (com.android.fused-library), not in the app module. Only {@code platform()} /
 *       {@code enforcedPlatform()} entries stay in the app module.</li>
 *   <li>With the "gradle_build/minification" export option, R8 keeps every GodotPlugin subclass
 *       and every {@code @UsedByGodot} member. Anything else reached via reflection needs a rule
 *       in {@code android/config/consumer-rules.pro}.</li>
 * </ul>
 */
public class NativeCameraPlugin extends GodotPlugin {
	public static final String CLASS_NAME = NativeCameraPlugin.class.getSimpleName();
	static final String LOG_TAG = "godot::" + CLASS_NAME;

	private static final SignalInfo CAMERA_PERMISSION_GRANTED_SIGNAL = new SignalInfo("camera_permission_granted");
	private static final SignalInfo CAMERA_PERMISSION_DENIED_SIGNAL = new SignalInfo("camera_permission_denied");
	private static final SignalInfo FRAME_AVAILABLE_SIGNAL = new SignalInfo("frame_available", Dictionary.class);
	private static final SignalInfo ZOOM_CHANGED_SIGNAL = new SignalInfo("zoom_changed", Double.class);

	private static final int CAMERA_PERMISSION_REQUEST = 1001;

	private CameraDevice camera;
	private CameraCaptureSession session;
	private ImageReader reader;
	private HandlerThread bgThread;
	private Handler bgHandler;

	private byte[] frameBuffer;
	private volatile int framesToSkipDivisor;
	private volatile int rotation;
	private volatile OutputFormat outputFormat = OutputFormat.RGBA;
	private volatile boolean mirrorHorizontal;
	private volatile boolean mirrorVertical;
	/** Target width for post-capture scaling; 0 means disabled. */
	private volatile int scaleWidth;
	/** Target height for post-capture scaling; 0 means disabled. */
	private volatile int scaleHeight;

	/**
	 * When true, the rotation applied to each frame is computed automatically
	 * from the camera sensor orientation and the live device orientation instead
	 * of using the fixed {@link #rotation} value supplied by the caller.
	 */
	private volatile boolean autoUpright;

	/**
	 * Clockwise angle (0 / 90 / 180 / 270) that the camera sensor image must
	 * be rotated to be upright when the device is in its natural (portrait)
	 * orientation.  Populated from {@link CameraCharacteristics#SENSOR_ORIENTATION}
	 * each time {@link #start} is called.
	 */
	private volatile int sensorOrientation;

	/**
	 * True when the active camera is front-facing.  Used by
	 * {@link #computeUprightRotation()} to mirror-compensate the rotation
	 * formula for selfie cameras.
	 */
	private volatile boolean isFrontFacingCamera;

	/** Zoom range of the active camera; read in {@link #openCamera}. */
	private volatile ZoomRange zoomRange = new ZoomRange(ZoomRange.DEFAULT_ZOOM, ZoomRange.DEFAULT_ZOOM, false);

	/** Sensor active array of the active camera, used to compute the crop region before API 30. */
	private volatile Rect activeArraySize;

	/** Zoom factor most recently requested with {@link #set_zoom}; reset to 1.0 by {@link #start}. */
	private volatile float requestedZoom = ZoomRange.DEFAULT_ZOOM;

	/**
	 * True when {@link #set_zoom} was called and the zoom hasn't been applied yet, for example
	 * because the capture session was still being configured.
	 */
	private volatile boolean zoomPending = false;

	/** Whether the active camera has a flash; read in {@link #openCamera}. */
	private volatile boolean hasFlash = false;

	/** Flashlight state most recently requested with {@link #set_flashlight}; reset by {@link #start}. */
	private volatile boolean flashlightOn = false;

	/** True when {@link #set_flashlight} was called and the new state hasn't been applied yet. */
	private volatile boolean flashlightPending = false;

	/**
	 * Builder of the repeating capture request; updated by {@link #applyPendingZoom} and
	 * {@link #applyPendingFlashlight}.
	 */
	private volatile CaptureRequest.Builder previewRequestBuilder;

	private int frameCounter = 0;

	private volatile boolean running = false;

	public NativeCameraPlugin(Godot godot) {
		super(godot);
	}

	@Override
	public String getPluginName() {
		return CLASS_NAME;
	}

	@Override
	public Set<SignalInfo> getPluginSignals() {
		Set<SignalInfo> signals = new HashSet<>();
		signals.add(CAMERA_PERMISSION_GRANTED_SIGNAL);
		signals.add(CAMERA_PERMISSION_DENIED_SIGNAL);
		signals.add(FRAME_AVAILABLE_SIGNAL);
		signals.add(ZOOM_CHANGED_SIGNAL);
		return signals;
	}

	@UsedByGodot
	public boolean has_camera_permission() {
		Activity activity = getActivity();

		return (ContextCompat.checkSelfPermission(activity, Manifest.permission.CAMERA)
				== PackageManager.PERMISSION_GRANTED);
	}

	@UsedByGodot
	public void request_camera_permission() {
		Activity activity = getActivity();

		if (ContextCompat.checkSelfPermission(activity, Manifest.permission.CAMERA)
				== PackageManager.PERMISSION_GRANTED) {
			Log.w(LOG_TAG, "request_camera_permission(): Camera permission already granted");
			return;
		}

		ActivityCompat.requestPermissions(
				activity,
				new String[]{Manifest.permission.CAMERA},
				CAMERA_PERMISSION_REQUEST
		);
	}

	@UsedByGodot
	public Object[] get_all_cameras() {
		Activity activity = getActivity();

		List<Dictionary> resultList = new ArrayList<>();

		if (ContextCompat.checkSelfPermission(activity, Manifest.permission.CAMERA)
				!= PackageManager.PERMISSION_GRANTED) {
			Log.e(LOG_TAG, "get_all_cameras(): Camera permission not granted");
			return resultList.toArray();
		}

		CameraManager manager = (CameraManager) activity.getSystemService(Context.CAMERA_SERVICE);

		try {
			String[] cameraIds = manager.getCameraIdList();
			for (String cameraId : cameraIds) {
				try {
					CameraInfo cameraInfo = new CameraInfo(cameraId, manager.getCameraCharacteristics(cameraId));
					resultList.add(cameraInfo.buildRawData());
				} catch (Exception e) {
					Log.w(LOG_TAG, "get_all_cameras(): Skipping camera " + cameraId, e);
				}
			}
		} catch (CameraAccessException | SecurityException e) {
			Log.e(LOG_TAG, "get_all_cameras(): Failed to generate camera list", e);
		}

		return resultList.toArray();
	}

	@UsedByGodot
	public void start(Dictionary requestDict) {
		Activity activity = getActivity();

		if (ContextCompat.checkSelfPermission(activity, Manifest.permission.CAMERA)
				!= PackageManager.PERMISSION_GRANTED) {
			Log.e(LOG_TAG, "start(): Camera permission not granted");
			return;
		}

		if (running) {
			return;
		}

		running = true;
		startThread();

		FeedRequest feedRequest = new FeedRequest(requestDict);
		framesToSkipDivisor = feedRequest.getFramesToSkip() + 1;
		rotation = feedRequest.getRotation(); // degrees
		outputFormat = feedRequest.getOutputFormat();
		mirrorHorizontal = feedRequest.isMirrorHorizontal();
		mirrorVertical = feedRequest.isMirrorVertical();
		scaleWidth = feedRequest.getScaleWidth();
		scaleHeight = feedRequest.getScaleHeight();
		autoUpright = feedRequest.isAutoUpright();
		requestedZoom = ZoomRange.DEFAULT_ZOOM;
		zoomPending = false;
		flashlightOn = false;
		flashlightPending = false;
		openCamera(feedRequest);
	}

	/**
	 * Sets the zoom factor of the running camera feed. The factor is clamped to the camera's
	 * zoom range, and the applied value is emitted with the {@code zoom_changed} signal.
	 * If the capture session is still being configured, the zoom is applied once it is ready.
	 */
	/**
	 * Turns the flashlight (torch) of the running camera feed on or off. Turning it on is refused
	 * for cameras without a flash. If the capture session is still being configured, the state is
	 * applied once it is ready.
	 */
	@UsedByGodot
	public void set_flashlight(boolean on) {
		Handler handler = bgHandler;
		if (!running || handler == null) {
			Log.e(LOG_TAG, "set_flashlight(): Camera feed is not running");
			return;
		}

		if (on && !hasFlash) {
			Log.e(LOG_TAG, "set_flashlight(): The active camera has no flash");
			return;
		}

		flashlightOn = on;
		flashlightPending = true;
		handler.post(this::applyPendingFlashlight);
	}

	@UsedByGodot
	public void set_zoom(float factor) {
		Handler handler = bgHandler;
		if (!running || handler == null) {
			Log.e(LOG_TAG, "set_zoom(): Camera feed is not running");
			return;
		}

		requestedZoom = factor;
		zoomPending = true;
		handler.post(this::applyPendingZoom);
	}

	@UsedByGodot
	public void stop() {
		running = false; // Immediate stop flag
		zoomPending = false;
		flashlightPending = false;
		previewRequestBuilder = null;
		if (session != null) {
			session.close();
			session = null;
		}
		if (camera != null) {
			camera.close();
			camera = null;
		}
		if (reader != null) {
			reader.close();
			reader = null;
		}
		stopThread();
	}

	private void startThread() {
		bgThread = new HandlerThread("CameraCaptureThread");
		bgThread.start();
		bgHandler = new Handler(bgThread.getLooper());
	}

	private void stopThread() {
		if (bgThread != null) {
			bgThread.quitSafely();
			try {
				bgThread.join();
				bgThread = null;
				bgHandler = null;
			} catch (InterruptedException e) {
				Log.e(LOG_TAG, "stopThread(): Failed", e);
			}
		}
	}

	private void openCamera(FeedRequest request) {
		Activity activity = getActivity();

		CameraManager manager = (CameraManager) activity.getSystemService(Context.CAMERA_SERVICE);
		try {
			// Read sensor orientation and lens facing so that computeUprightRotation()
			// has the information it needs without touching the (potentially slow)
			// CameraCharacteristics API on every frame.
			CameraCharacteristics characteristics = manager.getCameraCharacteristics(request.getCameraId());

			Integer sensorOrientationValue = characteristics.get(CameraCharacteristics.SENSOR_ORIENTATION);
			sensorOrientation = (sensorOrientationValue != null) ? sensorOrientationValue : 0;

			Integer lensFacing = characteristics.get(CameraCharacteristics.LENS_FACING);
			isFrontFacingCamera = (lensFacing != null && lensFacing == CameraCharacteristics.LENS_FACING_FRONT);

			zoomRange = ZoomRange.fromCharacteristics(characteristics, Build.VERSION.SDK_INT);
			activeArraySize = characteristics.get(CameraCharacteristics.SENSOR_INFO_ACTIVE_ARRAY_SIZE);

			Boolean flashAvailable = characteristics.get(CameraCharacteristics.FLASH_INFO_AVAILABLE);
			hasFlash = Boolean.TRUE.equals(flashAvailable);

			Log.d(LOG_TAG, String.format(
					"openCamera(): sensorOrientation=%d, isFrontFacing=%b, autoUpright=%b, zoom=%.2f-%.2f",
					sensorOrientation, isFrontFacingCamera, autoUpright,
					zoomRange.getMinZoom(), zoomRange.getMaxZoom()));

			reader = ImageReader.newInstance(request.getWidth(), request.getHeight(), ImageFormat.YUV_420_888, 2);
			reader.setOnImageAvailableListener(this::onImageAvailable, bgHandler);

			manager.openCamera(request.getCameraId(), deviceCallback, bgHandler);
		} catch (CameraAccessException | SecurityException e) {
			Log.e(LOG_TAG, "openCamera(): Failed", e);
		}
	}

	/**
	 * Computes the clockwise rotation (in degrees) required to produce an upright
	 * image for the currently active camera and the current device orientation.
	 *
	 * <p>The algorithm follows the standard Camera2 guidance:
	 * <ul>
	 *   <li>Back-facing: {@code (sensorOrientation − deviceDegrees + 360) % 360}</li>
	 *   <li>Front-facing: {@code (sensorOrientation + deviceDegrees + 360) % 360}<br>
	 *       The extra compensation accounts for the horizontal mirror inherent to
	 *       front cameras — the sensor rotation and the device rotation add rather
	 *       than subtract.</li>
	 * </ul>
	 *
	 * <p>This method is called once per processed frame and is intentionally
	 * lightweight: the only dynamic read is {@link android.view.Display#getRotation()}.
	 */
	private int computeUprightRotation() {
		Activity activity = getActivity();

		int surfaceRotation;
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
			android.view.Display display = activity.getDisplay();
			surfaceRotation = (display != null) ? display.getRotation() : Surface.ROTATION_0;
		} else {
			WindowManager wm = (WindowManager) activity.getSystemService(Context.WINDOW_SERVICE);
			//noinspection deprecation
			surfaceRotation = wm.getDefaultDisplay().getRotation();
		}

		int deviceDegrees;
		switch (surfaceRotation) {
			case Surface.ROTATION_90:  deviceDegrees = 90;  break;
			case Surface.ROTATION_180: deviceDegrees = 180; break;
			case Surface.ROTATION_270: deviceDegrees = 270; break;
			default:                   deviceDegrees = 0;   break;
		}

		int uprightRotation;
		if (isFrontFacingCamera) {
			// Front cameras are horizontally mirrored: sensor and device rotations add.
			uprightRotation = (sensorOrientation + deviceDegrees + 360) % 360;
		} else {
			// Back cameras: sensor rotation minus device rotation.
			uprightRotation = (sensorOrientation - deviceDegrees + 360) % 360;
		}

		Log.v(LOG_TAG, String.format(
				"computeUprightRotation(): deviceDegrees=%d, sensorOrientation=%d, result=%d",
				deviceDegrees, sensorOrientation, uprightRotation));

		return uprightRotation;
	}

	void emitFrame(byte[] buffer, int width, int height, int rotation, OutputFormat format) {
		Activity activity = getActivity();

		Log.d(LOG_TAG, String.format(
				"emitFrame(): Emitting frame buffer size: %d image size: %dx%d, rotation: %d, format: %s",
				buffer.length, width, height, rotation, format
		));

		// Run on Android UI thread -> Godot main thread
		activity.runOnUiThread(() -> {
			emitSignal(FRAME_AVAILABLE_SIGNAL.getName(), new FrameInfo(buffer.clone(), width,
					height, rotation, format).buildRawData());
		});
	}

	private final CameraDevice.StateCallback deviceCallback = new CameraDevice.StateCallback() {
		@Override
		public void onOpened(CameraDevice cameraDevice) {
			camera = cameraDevice;
			createCameraPreviewSession();
		}

		@Override
		public void onDisconnected(CameraDevice cameraDevice) {
			cameraDevice.close();
		}

		@Override
		public void onError(CameraDevice cameraDevice, int error) {
			cameraDevice.close();
		}
	};

	private void createCameraPreviewSession() {
		try {
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
				// Use modern SessionConfiguration for API 28+
				OutputConfiguration outputConfig = new OutputConfiguration(reader.getSurface());

				// Ensure the callback runs on our background thread
				Executor executor = bgHandler::post;

				SessionConfiguration sessionConfig = new SessionConfiguration(
						SessionConfiguration.SESSION_REGULAR,
						Collections.singletonList(outputConfig),
						executor,
						sessionCallback
				);
				camera.createCaptureSession(sessionConfig);
			} else {
				// This is necessary for devices running Android 8.1 or lower
				createLegacyCaptureSession();
			}
		} catch (CameraAccessException e) {
			e.printStackTrace();
		}
	}

	@SuppressWarnings("deprecation")
	private void createLegacyCaptureSession() throws CameraAccessException {
		camera.createCaptureSession(
				Collections.singletonList(reader.getSurface()),
				sessionCallback,
				bgHandler
		);
	}

	private final CameraCaptureSession.StateCallback sessionCallback =
			new CameraCaptureSession.StateCallback() {
				@Override
				public void onConfigured(CameraCaptureSession captureSession) {
					session = captureSession;
					try {
						CaptureRequest.Builder req = camera.createCaptureRequest(CameraDevice.TEMPLATE_PREVIEW);
						req.addTarget(reader.getSurface());
						req.set(CaptureRequest.CONTROL_AF_MODE, CaptureRequest.CONTROL_AF_MODE_CONTINUOUS_PICTURE);
						previewRequestBuilder = req;
						session.setRepeatingRequest(req.build(), null, bgHandler);

						// Apply a zoom or flashlight state requested while the session was configured
						applyPendingZoom();
						applyPendingFlashlight();
					} catch (CameraAccessException e) {
						e.printStackTrace();
					}
				}

				@Override
				public void onConfigureFailed(CameraCaptureSession session) {
				}
			};

	/**
	 * Applies the most recently requested zoom to the repeating capture request and emits the
	 * applied factor. Runs on the camera background thread. Does nothing until the capture
	 * session is configured; {@code onConfigured} calls it again then.
	 */
	private void applyPendingZoom() {
		CaptureRequest.Builder builder = previewRequestBuilder;
		CameraCaptureSession activeSession = session;
		if (!running || !zoomPending || builder == null || activeSession == null) {
			return;
		}

		// Clear the flag before reading the factor, so that a set_zoom() call made while this
		// runs posts another update instead of being lost
		zoomPending = false;
		ZoomRange range = zoomRange;
		float appliedZoom = range.clamp(requestedZoom);

		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && range.usesZoomRatio()) {
			builder.set(CaptureRequest.CONTROL_ZOOM_RATIO, appliedZoom);
		} else {
			Rect activeArray = activeArraySize;
			if (activeArray == null) {
				Log.w(LOG_TAG, "applyPendingZoom(): Sensor active array size unavailable; zoom not applied");
				appliedZoom = ZoomRange.DEFAULT_ZOOM;
			} else {
				int[] crop = ZoomRange.computeCropRegion(activeArray.width(), activeArray.height(), appliedZoom);
				builder.set(CaptureRequest.SCALER_CROP_REGION, new Rect(crop[0], crop[1], crop[2], crop[3]));
			}
		}

		try {
			activeSession.setRepeatingRequest(builder.build(), null, bgHandler);
		} catch (CameraAccessException | IllegalStateException e) {
			Log.e(LOG_TAG, "applyPendingZoom(): Failed to apply zoom", e);
			return;
		}

		emitZoomChanged(appliedZoom);
	}

	/**
	 * Applies the most recently requested flashlight state to the repeating capture request.
	 * Runs on the camera background thread. Does nothing until the capture session is configured;
	 * {@code onConfigured} calls it again then.
	 */
	private void applyPendingFlashlight() {
		CaptureRequest.Builder builder = previewRequestBuilder;
		CameraCaptureSession activeSession = session;
		if (!running || !flashlightPending || builder == null || activeSession == null) {
			return;
		}

		// Clear the flag before reading the state, so that a set_flashlight() call made while this
		// runs posts another update instead of being lost
		flashlightPending = false;
		boolean on = flashlightOn;

		builder.set(CaptureRequest.FLASH_MODE,
				on ? CaptureRequest.FLASH_MODE_TORCH : CaptureRequest.FLASH_MODE_OFF);

		try {
			activeSession.setRepeatingRequest(builder.build(), null, bgHandler);
			Log.d(LOG_TAG, "applyPendingFlashlight(): Flashlight " + (on ? "on" : "off"));
		} catch (CameraAccessException | IllegalStateException e) {
			Log.e(LOG_TAG, "applyPendingFlashlight(): Failed to set the flashlight", e);
		}
	}

	void emitZoomChanged(float factor) {
		Log.d(LOG_TAG, String.format("emitZoomChanged(): Zoom factor: %.2f", factor));

		// Run on Android UI thread -> Godot main thread, like frame_available
		getActivity().runOnUiThread(() -> emitSignal(ZOOM_CHANGED_SIGNAL.getName(), (double) factor));
	}

	private void onImageAvailable(ImageReader reader) {
		if (!running) {
			return;
		}

		try {
			Image image = reader.acquireLatestImage();
			if (image == null) {
				return;
			}

			if (!running) {
				image.close();
				return;
			}

			frameCounter++;
			if (frameCounter % framesToSkipDivisor != 0) {
				image.close();
				return;
			}

			int width = image.getWidth();
			int height = image.getHeight();
			OutputFormat format = outputFormat;
			Image.Plane[] planes = image.getPlanes();

			// Full-resolution plane: RGBA converted from YUV, or the Y (luma) plane as is
			int bytesPerPixel = (format == OutputFormat.RGBA) ? 4 : 1;
			int requiredSize = width * height * bytesPerPixel;

			if (frameBuffer == null || frameBuffer.length != requiredSize) {
				frameBuffer = new byte[requiredSize];
			}

			byte[] output = frameBuffer;

			if (format == OutputFormat.RGBA) {
				convertYuvToRgba(planes, width, height, output);
			} else {
				copyLumaPlane(planes[0], width, height, output);
			}

			// Half-resolution plane of interleaved U and V bytes (NV12), for raw YUV frames
			byte[] chroma = null;
			int chromaWidth = OutputFormat.uvPlaneWidth(width);
			int chromaHeight = OutputFormat.uvPlaneHeight(height);

			if (format == OutputFormat.YUV_RAW) {
				Image.Plane uPlane = planes[1];
				Image.Plane vPlane = planes[2];
				chroma = new byte[chromaWidth * chromaHeight * 2];
				interleaveChroma(uPlane.getBuffer(), uPlane.getRowStride(), uPlane.getPixelStride(),
						vPlane.getBuffer(), vPlane.getRowStride(), vPlane.getPixelStride(),
						chromaWidth, chromaHeight, chroma);
			}

			// When auto_upright is enabled, derive the required rotation from the
			// camera sensor orientation and the live device orientation rather than
			// using the fixed value set by the caller.
			int effectiveRotation = autoUpright ? computeUprightRotation() : rotation;

			// Rotation, mirroring and scaling are applied to each plane. Scaling is applied
			// last so that scale_width and scale_height describe the final emitted dimensions.
			boolean scale = scaleWidth > 0 && scaleHeight > 0;
			RotationResult processed = processPlane(output, width, height, bytesPerPixel, effectiveRotation,
					mirrorHorizontal, mirrorVertical, scale ? scaleWidth : 0, scale ? scaleHeight : 0);
			output = processed.buffer;
			width = processed.width;
			height = processed.height;

			if (chroma != null) {
				RotationResult processedChroma = processPlane(chroma, chromaWidth, chromaHeight, 2,
						effectiveRotation, mirrorHorizontal, mirrorVertical,
						scale ? OutputFormat.uvPlaneWidth(scaleWidth) : 0,
						scale ? OutputFormat.uvPlaneHeight(scaleHeight) : 0);
				output = concat(output, processedChroma.buffer);
			}

			if (running) {
				emitFrame(output, width, height, effectiveRotation, format);
			}

			image.close();
		} catch (Exception e) {
			Log.e(LOG_TAG, "onImageAvailable(): Error while processing frame", e);
		}
	}

	@Override
	public void onMainRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
		super.onMainRequestPermissionsResult(requestCode, permissions, grantResults);

		if (requestCode == CAMERA_PERMISSION_REQUEST) {
			if (grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
				Log.d(LOG_TAG, "Camera Permission Granted by user");
				emitSignal(CAMERA_PERMISSION_GRANTED_SIGNAL.getName());
			} else {
				Log.d(LOG_TAG, "Camera Permission Denied by user");
				emitSignal(CAMERA_PERMISSION_DENIED_SIGNAL.getName());
			}
		}
	}

	@Override
	public void onGodotSetupCompleted() {
		super.onGodotSetupCompleted();

		// TODO: Godot is ready
	}

	@Override
	public void onMainDestroy() {
		// TODO: Plugin cleanup
	}

	/**
	 * Converts the YUV_420_888 planes of a camera image to RGBA (4 bytes per pixel).
	 */
	private static void convertYuvToRgba(Image.Plane[] planes, int width, int height, byte[] output) {
		Image.Plane yPlane = planes[0];
		ByteBuffer yBuffer = yPlane.getBuffer();
		int yRowStride = yPlane.getRowStride();
		int yPixelStride = yPlane.getPixelStride(); // Usually 1
		int offset = 0;

		// Color processing (YUV -> RGBA conversion)
		Image.Plane uPlane = planes[1];
		Image.Plane vPlane = planes[2];

		ByteBuffer uBuffer = uPlane.getBuffer();
		ByteBuffer vBuffer = vPlane.getBuffer();

		int uRowStride = uPlane.getRowStride();
		int vRowStride = vPlane.getRowStride();
		int uPixelStride = uPlane.getPixelStride();
		int vPixelStride = vPlane.getPixelStride();

		for (int y = 0; y < height; y++) {
			int yRowStart = y * yRowStride;
			int uvRowStart = (y / 2) * uRowStride; // UV is subsampled vertically

			for (int x = 0; x < width; x++) {
				// Get Y
				int yVal = yBuffer.get(yRowStart + x * yPixelStride) & 0xFF;

				// Get U and V (Subsampled 2x2)
				int uvCol = (x / 2) * uPixelStride;
				int uVal = (uBuffer.get(uvRowStart + uvCol) & 0xFF) - 128;
				int vVal = (vBuffer.get(uvRowStart + uvCol) & 0xFF) - 128;

				// YUV to RGB Conversion
				// R = Y + 1.402 * V
				// G = Y - 0.34414 * U - 0.71414 * V
				// B = Y + 1.772 * U

				int r = (int) (yVal + 1.402f * vVal);
				int g = (int) (yVal - 0.34414f * uVal - 0.71414f * vVal);
				int b = (int) (yVal + 1.772f * uVal);

				// Clamp and Write RGBA (4 bytes)
				output[offset++] = (byte) (r < 0 ? 0 : (r > 255 ? 255 : r)); // R
				output[offset++] = (byte) (g < 0 ? 0 : (g > 255 ? 255 : g)); // G
				output[offset++] = (byte) (b < 0 ? 0 : (b > 255 ? 255 : b)); // B
				output[offset++] = (byte) 255; // Alpha (Opaque)
			}
		}
	}

	/**
	 * Copies the Y (luma) plane of a camera image into {@code output}, one byte per pixel.
	 */
	private static void copyLumaPlane(Image.Plane yPlane, int width, int height, byte[] output) {
		ByteBuffer yBuffer = yPlane.getBuffer();
		int yRowStride = yPlane.getRowStride();
		int yPixelStride = yPlane.getPixelStride(); // Usually 1

		if (yPixelStride == 1 && yRowStride == width) {
			yBuffer.get(output, 0, width * height);
		} else {
			int offset = 0;
			for (int y = 0; y < height; y++) {
				int rowStart = y * yRowStride;
				for (int x = 0; x < width; x++) {
					output[offset++] = yBuffer.get(rowStart + x * yPixelStride);
				}
			}
		}
	}

	/**
	 * Writes the U and V planes of a camera image into {@code output} as interleaved U/V byte
	 * pairs (the chroma plane of NV12), honoring each plane's row and pixel strides.
	 */
	static void interleaveChroma(ByteBuffer uBuffer, int uRowStride, int uPixelStride,
			ByteBuffer vBuffer, int vRowStride, int vPixelStride,
			int chromaWidth, int chromaHeight, byte[] output) {
		int offset = 0;
		for (int row = 0; row < chromaHeight; row++) {
			int uRowStart = row * uRowStride;
			int vRowStart = row * vRowStride;
			for (int col = 0; col < chromaWidth; col++) {
				output[offset++] = uBuffer.get(uRowStart + col * uPixelStride);
				output[offset++] = vBuffer.get(vRowStart + col * vPixelStride);
			}
		}
	}

	static byte[] concat(byte[] first, byte[] second) {
		byte[] result = new byte[first.length + second.length];
		System.arraycopy(first, 0, result, 0, first.length);
		System.arraycopy(second, 0, result, first.length, second.length);
		return result;
	}

	static class RotationResult {
		byte[] buffer;
		int width;
		int height;

		RotationResult(byte[] buffer, int width, int height) {
			this.buffer = buffer;
			this.width = width;
			this.height = height;
		}
	}

	/**
	 * Rotates, then mirrors, then scales one plane of {@code bytesPerPixel} bytes per pixel.
	 * Scaling is skipped when {@code scaleWidth} or {@code scaleHeight} is 0, or when the plane
	 * already has that size.
	 */
	static RotationResult processPlane(byte[] src, int width, int height, int bytesPerPixel, int rotation,
			boolean mirrorHorizontal, boolean mirrorVertical, int scaleWidth, int scaleHeight) {
		RotationResult result = rotatePlane(src, width, height, bytesPerPixel, rotation);
		byte[] buffer = result.buffer;
		int w = result.width;
		int h = result.height;

		if (mirrorHorizontal || mirrorVertical) {
			buffer = mirrorPlane(buffer, w, h, bytesPerPixel, mirrorHorizontal, mirrorVertical);
		}

		if (scaleWidth > 0 && scaleHeight > 0 && (scaleWidth != w || scaleHeight != h)) {
			buffer = scalePlane(buffer, w, h, scaleWidth, scaleHeight, bytesPerPixel);
			w = scaleWidth;
			h = scaleHeight;
		}

		return new RotationResult(buffer, w, h);
	}

	/**
	 * Rotates a plane of {@code bytesPerPixel} bytes per pixel clockwise by 0, 90, 180 or 270
	 * degrees. A rotation of 0 returns {@code src} itself.
	 */
	static RotationResult rotatePlane(byte[] src, int width, int height, int bytesPerPixel, int rotation) {
		rotation = ((rotation % 360) + 360) % 360;

		if (rotation == 0) {
			return new RotationResult(src, width, height);
		}

		int newWidth = (rotation == 90 || rotation == 270) ? height : width;
		int newHeight = (rotation == 90 || rotation == 270) ? width : height;

		byte[] dst = new byte[width * height * bytesPerPixel];

		for (int y = 0; y < height; y++) {
			for (int x = 0; x < width; x++) {
				int dx = 0;
				int dy = 0;

				switch (rotation) {
					case 90:
						dx = height - 1 - y;
						dy = x;
						break;
					case 180:
						dx = width - 1 - x;
						dy = height - 1 - y;
						break;
					case 270:
						dx = y;
						dy = width - 1 - x;
						break;
				}

				System.arraycopy(src, (y * width + x) * bytesPerPixel,
						dst, (dy * newWidth + dx) * bytesPerPixel, bytesPerPixel);
			}
		}

		return new RotationResult(dst, newWidth, newHeight);
	}

	/**
	 * Mirrors a plane of {@code bytesPerPixel} bytes per pixel horizontally, vertically, or both.
	 * Dimensions are unchanged; only pixel positions are swapped.
	 */
	static byte[] mirrorPlane(byte[] src, int width, int height, int bytesPerPixel,
			boolean horizontal, boolean vertical) {
		byte[] dst = new byte[width * height * bytesPerPixel];
		for (int y = 0; y < height; y++) {
			int dy = vertical ? (height - 1 - y) : y;
			for (int x = 0; x < width; x++) {
				int dx = horizontal ? (width - 1 - x) : x;
				System.arraycopy(src, (y * width + x) * bytesPerPixel,
						dst, (dy * width + dx) * bytesPerPixel, bytesPerPixel);
			}
		}
		return dst;
	}

	/**
	 * Scales a plane of {@code bytesPerPixel} bytes per pixel to {@code dstW × dstH} using
	 * nearest-neighbour interpolation.
	 */
	static byte[] scalePlane(byte[] src, int srcW, int srcH, int dstW, int dstH, int bytesPerPixel) {
		byte[] dst = new byte[dstW * dstH * bytesPerPixel];
		for (int dy = 0; dy < dstH; dy++) {
			int sy = dy * srcH / dstH;
			for (int dx = 0; dx < dstW; dx++) {
				int sx = dx * srcW / dstW;
				System.arraycopy(src, (sy * srcW + sx) * bytesPerPixel,
						dst, (dy * dstW + dx) * bytesPerPixel, bytesPerPixel);
			}
		}
		return dst;
	}

	private static RotationResult rotateRGBA(byte[] src, int width, int height, int rotation) {
		return rotatePlane(src, width, height, 4, rotation);
	}

	private static RotationResult rotateGray(byte[] src, int width, int height, int rotation) {
		return rotatePlane(src, width, height, 1, rotation);
	}

	/**
	 * Scales an RGBA (4 bytes/pixel) frame buffer to {@code dstW × dstH} using
	 * nearest-neighbour interpolation. Applied after rotation and mirroring.
	 */
	static byte[] scaleRGBA(byte[] src, int srcW, int srcH, int dstW, int dstH) {
		return scalePlane(src, srcW, srcH, dstW, dstH, 4);
	}

	/**
	 * Scales a grayscale (1 byte/pixel) frame buffer to {@code dstW × dstH} using
	 * nearest-neighbour interpolation. Applied after rotation and mirroring.
	 */
	static byte[] scaleGray(byte[] src, int srcW, int srcH, int dstW, int dstH) {
		return scalePlane(src, srcW, srcH, dstW, dstH, 1);
	}
}
