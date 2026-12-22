import 'dart:ui_web' as ui_web;
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

class GoogleMapEmbed extends StatefulWidget {
  final double lat;
  final double lng;
  final String title;

  const GoogleMapEmbed({
    super.key,
    required this.lat,
    required this.lng,
    required this.title,
  });

  @override
  State<GoogleMapEmbed> createState() => _GoogleMapEmbedState();
}

class _GoogleMapEmbedState extends State<GoogleMapEmbed> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'google-map-${widget.lat}-${widget.lng}-${identityHashCode(this)}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..title = widget.title
        ..src =
            'https://maps.google.com/maps?q=${widget.lat},${widget.lng}&t=&z=16&ie=UTF8&iwloc=&output=embed'
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allowFullscreen = true;
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
