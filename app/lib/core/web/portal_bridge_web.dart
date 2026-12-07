import 'dart:convert';
import 'dart:js_interop';

@JS('window.parent')
external _Window get _parent;

@JS('window.location.origin')
external String get _origin;

extension type _Window._(JSObject _) implements JSObject {
  external void postMessage(JSAny message, String targetOrigin);
}

/// Manda uma mensagem ao portal (a página que abre o app num iframe). Só para
/// a mesma origem: o portal confere a origem e o iframe de quem enviou.
void notifyPortal(Map<String, Object?> message) {
  _parent.postMessage(jsonEncode(message).toJS, _origin);
}
