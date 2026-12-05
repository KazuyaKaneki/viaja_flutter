import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external JSObject? get _navigator;

@JS('Notification')
external JSObject? get _notificationApi;

Future<bool> requestWebCameraPermission() async {
  try {
    final nav = _navigator;
    if (nav == null) return false;
    final mediaDevices = nav['mediaDevices'] as JSObject?;
    if (mediaDevices == null) return false;

    final constraints = JSObject();
    constraints['video'] = true.toJS;

    final promise = mediaDevices.callMethod<JSPromise<JSObject?>>(
      'getUserMedia'.toJS,
      constraints,
    );
    final stream = await promise.toDart;
    if (stream != null) {
      final tracks = stream.callMethod<JSArray<JSObject>>('getTracks'.toJS);
      for (final track in tracks.toDart) {
        track.callMethod<JSAny?>('stop'.toJS);
      }
      return true;
    }
    return false;
  } catch (_) {
    return false;
  }
}

Future<bool> requestWebNotificationPermission() async {
  try {
    final api = _notificationApi;
    if (api == null) return false;
    final promise = api.callMethod<JSPromise<JSString>>('requestPermission'.toJS);
    final status = (await promise.toDart).toDart;
    return status == 'granted';
  } catch (_) {
    return false;
  }
}
