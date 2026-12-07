import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';

bool get isWebPlatform => true;

Completer<bool>? _mapsLoadCompleter;
int _viewCounter = 0;

bool _hasGoogleStreetViewApi() {
  final google = globalContext.getProperty('google'.toJS);
  if (google == null || !google.isA<JSObject>()) return false;
  final maps = (google as JSObject).getProperty('maps'.toJS);
  if (maps == null || !maps.isA<JSObject>()) return false;
  final sv = (maps as JSObject).getProperty('StreetViewPanorama'.toJS);
  return sv != null && !sv.isUndefined && !sv.isNull;
}

/// Dynamically loads Google Maps JavaScript API at runtime using [apiKey]
/// (kept out of committed `web/index.html`).
Future<bool> ensureGoogleMapsJsLoaded(String apiKey) async {
  if (_hasGoogleStreetViewApi()) return true;
  if (apiKey.trim().isEmpty) return false;
  if (_mapsLoadCompleter != null) return _mapsLoadCompleter!.future;

  final completer = Completer<bool>();
  _mapsLoadCompleter = completer;

  try {
    final doc = globalContext.getProperty('document'.toJS) as JSObject?;
    if (doc == null) {
      completer.complete(false);
      return completer.future;
    }

    final callbackName = '__bharatLensGmapsReady';
    globalContext.setProperty(
      callbackName.toJS,
      (() {
        if (!completer.isCompleted) {
          completer.complete(_hasGoogleStreetViewApi());
        }
      }).toJS,
    );

    final script =
        doc.callMethod('createElement'.toJS, 'script'.toJS) as JSObject;
    final src =
        'https://maps.googleapis.com/maps/api/js?key=${Uri.encodeQueryComponent(apiKey)}&callback=$callbackName';
    script.setProperty('src'.toJS, src.toJS);
    script.setProperty('async'.toJS, true.toJS);
    script.setProperty('defer'.toJS, true.toJS);
    script.setProperty(
      'onerror'.toJS,
      ((JSAny? _) {
        if (!completer.isCompleted) completer.complete(false);
      }).toJS,
    );

    final head = doc.getProperty('head'.toJS) as JSObject?;
    head?.callMethod('appendChild'.toJS, script);

    Timer(const Duration(seconds: 7), () {
      if (!completer.isCompleted) {
        completer.complete(_hasGoogleStreetViewApi());
      }
    });
  } catch (_) {
    if (!completer.isCompleted) completer.complete(false);
  }

  final ok = await completer.future;
  if (!ok) _mapsLoadCompleter = null;
  return ok;
}

Widget buildWebInteractivePanorama({
  required double lat,
  required double lng,
  String? panoId,
  required String apiKey,
  required VoidCallback onUnavailable,
}) {
  return _WebStreetViewEmbed(
    lat: lat,
    lng: lng,
    panoId: panoId,
    onUnavailable: onUnavailable,
  );
}

class _WebStreetViewEmbed extends StatefulWidget {
  final double lat;
  final double lng;
  final String? panoId;
  final VoidCallback onUnavailable;

  const _WebStreetViewEmbed({
    required this.lat,
    required this.lng,
    this.panoId,
    required this.onUnavailable,
  });

  @override
  State<_WebStreetViewEmbed> createState() => _WebStreetViewEmbedState();
}

class _WebStreetViewEmbedState extends State<_WebStreetViewEmbed> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewCounter++;
    _viewType = 'bharat-lens-street-view-$_viewCounter';

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final doc = globalContext.getProperty('document'.toJS) as JSObject;
      final div = doc.callMethod('createElement'.toJS, 'div'.toJS) as JSObject;
      final style = div.getProperty('style'.toJS) as JSObject;
      style.setProperty('width'.toJS, '100%'.toJS);
      style.setProperty('height'.toJS, '100%'.toJS);
      style.setProperty('backgroundColor'.toJS, '#0F172A'.toJS);

      Future.microtask(() => _mountPanorama(div));
      return div;
    });
  }

  void _mountPanorama(JSObject container) {
    try {
      final google = globalContext.getProperty('google'.toJS) as JSObject?;
      final maps = google?.getProperty('maps'.toJS) as JSObject?;
      if (maps == null) {
        widget.onUnavailable();
        return;
      }

      final svServiceCtor =
          maps.getProperty('StreetViewService'.toJS) as JSFunction?;
      final panoCtor =
          maps.getProperty('StreetViewPanorama'.toJS) as JSFunction?;
      if (svServiceCtor == null || panoCtor == null) {
        widget.onUnavailable();
        return;
      }

      final svService = svServiceCtor.callAsConstructor<JSObject>();
      final req = JSObject();
      if (widget.panoId != null && widget.panoId!.isNotEmpty) {
        req.setProperty('pano'.toJS, widget.panoId!.toJS);
      } else {
        final pos = JSObject();
        pos.setProperty('lat'.toJS, widget.lat.toJS);
        pos.setProperty('lng'.toJS, widget.lng.toJS);
        req.setProperty('location'.toJS, pos);
        req.setProperty('radius'.toJS, 150.toJS);
        req.setProperty('source'.toJS, 'outdoor'.toJS);
      }

      final callback = ((JSAny? data, JSAny? status) {
        final statusStr = (status != null && status.isA<JSString>())
            ? (status as JSString).toDart
            : '';
        if (statusStr != 'OK' || data == null || !data.isA<JSObject>()) {
          widget.onUnavailable();
          return;
        }
        final dataObj = data as JSObject;
        final loc = dataObj.getProperty('location'.toJS) as JSObject?;
        final latLng = loc?.getProperty('latLng'.toJS);

        final opts = JSObject();
        if (latLng != null && !latLng.isNull && !latLng.isUndefined) {
          opts.setProperty('position'.toJS, latLng);
        }
        final pov = JSObject();
        pov.setProperty('heading'.toJS, 0.toJS);
        pov.setProperty('pitch'.toJS, 0.toJS);
        opts.setProperty('pov'.toJS, pov);
        opts.setProperty('addressControl'.toJS, true.toJS);
        opts.setProperty('fullscreenControl'.toJS, false.toJS);
        opts.setProperty('motionTracking'.toJS, false.toJS);

        panoCtor.callAsConstructor<JSObject>(container, opts);
      }).toJS;

      svService.callMethod('getPanorama'.toJS, req, callback);
    } catch (_) {
      widget.onUnavailable();
    }
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
