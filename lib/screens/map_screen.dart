import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:latlong2/latlong.dart';

import 'package:flutter_map/flutter_map.dart';

import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'attractions_screen.dart';

/// One feature from a GeoJSON layer (WGS84).
class GeoFeature {
  final String layer;
  final Map<String, dynamic> props;
  final List<List<LatLng>> polygons; // outer rings
  final List<List<LatLng>> lines;

  GeoFeature(this.layer, this.props, this.polygons, this.lines);

  String get kind => str(props['kind']);

  String get name => str(props['name']);
}

final Map<String, List<GeoFeature>> _geoCache = {};

Future<List<GeoFeature>> loadLayer(String id, String path) async {
  final key = '${store.importedDir ?? 'asset'}|$path';
  if (_geoCache.containsKey(key)) return _geoCache[key]!;
  final j = asMap(jsonDecode(await store.readText(path)));
  List<LatLng> ring(dynamic r) => (r as List)
      .map(
        (p) => LatLng(asNum((p as List)[1]).toDouble(), asNum(p[0]).toDouble()),
      )
      .toList();
  final out = <GeoFeature>[];
  for (final f in asMapList(j['features'])) {
    final g = asMap(f['geometry']);
    final coords = g['coordinates'];
    final polys = <List<LatLng>>[];
    final lines = <List<LatLng>>[];
    switch (str(g['type'])) {
      case 'Polygon':
        polys.add(ring((coords as List).first));
        break;
      case 'MultiPolygon':
        for (final p in coords as List) {
          polys.add(ring((p as List).first));
        }
        break;
      case 'LineString':
        lines.add(ring(coords));
        break;
      case 'MultiLineString':
        for (final l in coords as List) {
          lines.add(ring(l));
        }
        break;
    }
    out.add(GeoFeature(id, asMap(f['properties']), polys, lines));
  }
  return _geoCache[key] = out;
}

bool _inPolygon(LatLng p, List<LatLng> poly) {
  var inside = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final a = poly[i], b = poly[j];
    if ((a.latitude > p.latitude) != (b.latitude > p.latitude) &&
        p.longitude <
            (b.longitude - a.longitude) *
                    (p.latitude - a.latitude) /
                    (b.latitude - a.latitude) +
                a.longitude) {
      inside = !inside;
    }
  }
  return inside;
}

/// Distance in metres from p to a polyline (equirectangular approximation, fine at park scale).
double _distToLine(LatLng p, List<LatLng> line) {
  final kx = 111320 * math.cos(p.latitude * math.pi / 180), ky = 110540.0;
  var best = double.infinity;
  for (var i = 0; i < line.length - 1; i++) {
    final ax = (line[i].longitude - p.longitude) * kx,
        ay = (line[i].latitude - p.latitude) * ky;
    final bx = (line[i + 1].longitude - p.longitude) * kx,
        by = (line[i + 1].latitude - p.latitude) * ky;
    final dx = bx - ax, dy = by - ay;
    final len = dx * dx + dy * dy;
    var t = len == 0 ? 0.0 : -(ax * dx + ay * dy) / len;
    t = t.clamp(0.0, 1.0).toDouble();
    final cx = ax + t * dx, cy = ay + t * dy;
    best = math.min(best, math.sqrt(cx * cx + cy * cy));
  }
  return best;
}

double metresPerPixel(double lat, double zoom) =>
    156543.03392 * math.cos(lat * math.pi / 180) / math.pow(2, zoom);

class MapScreen extends StatefulWidget {
  final String view;
  final String? pin;

  const MapScreen({super.key, this.view = 'park', this.pin});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static final Map<String, bool> layerOn = {};
  gm.GoogleMapController? mc;
  late String view = widget.view;
  String? pinId;
  GeoFeature? feature;
  String readout = 'Tap the map for coordinates';
  double zoom = 11, centerLat = 34.14;
  final Map<String, List<GeoFeature>> layers = {};
  bool ready = false;
  bool explorerCollapsed = false;

  Map<String, dynamic> get maps => asMap(store.c['maps']);

  List<Map<String, dynamic>> get pins => asMapList(maps['pins']);

  List<Map<String, dynamic>> get layerCfg => asMapList(maps['layers']);

  LatLngBounds boundsOf(String v) {
    final b =
        asMap(asMap(maps['views'])[v])['bounds'] as List? ??
        [
          [34.08, 74.86],
          [34.2, 75.16],
        ];
    final a = b[0] as List, z = b[1] as List;
    return LatLngBounds(
      LatLng(asNum(a[0]).toDouble(), asNum(a[1]).toDouble()),
      LatLng(asNum(z[0]).toDouble(), asNum(z[1]).toDouble()),
    );
  }

  @override
  void initState() {
    super.initState();
    for (final l in layerCfg) {
      layerOn.putIfAbsent(str(l['id']), () => l['on'] != false);
    }
    layerOn.putIfAbsent('_pins', () => true);
    centerLat = boundsOf(view).center.latitude;
    _load();
    if (widget.pin != null) pinId = widget.pin;
  }

  Future<void> _load() async {
    for (final l in layerCfg) {
      try {
        layers[str(l['id'])] = await loadLayer(str(l['id']), str(l['file']));
      } catch (e) {
        if (mounted) showToast(context, 'Map layer missing: ${l['file']}');
      }
    }
    if (mounted) setState(() => ready = true);
  }

  Map<String, dynamic>? pinById(String? id) {
    for (final p in pins) {
      if (str(p['id']) == id) return p;
    }
    return null;
  }

  LatLng pinLL(Map<String, dynamic> p) =>
      LatLng(asNum(p['lat']).toDouble(), asNum(p['lng']).toDouble());

  void selectPin(String id, {bool move = true}) {
    final p = pinById(id);
    if (p == null) return;
    setState(() {
      pinId = id;
      feature = null;
      readout = fmtLL(pinLL(p).latitude, pinLL(p).longitude);
    });
    if (move) {
      try {
        mc?.animateCamera(
          gm.CameraUpdate.newLatLngZoom(
            gm.LatLng(pinLL(p).latitude, pinLL(p).longitude),
            12.5,
          ),
        );
      } catch (_) {}
    }
    store.track('item', 'maps', id);
  }

  void onTap(LatLng ll) {
    final tol = 22 * metresPerPixel(ll.latitude, zoom);
    GeoFeature? hit;
    // lines first (rivers, boundary), then lakes, then zones
    for (final fs in _visibleFeatures()) {
      for (final l in fs.lines) {
        if (_distToLine(ll, l) < tol) hit ??= fs;
      }
    }
    if (hit == null) {
      for (final kind in ['lake', 'zone']) {
        for (final fs in _visibleFeatures().where((f) => f.kind == kind)) {
          if (fs.polygons.any((poly) => _inPolygon(ll, poly))) hit ??= fs;
        }
      }
    }
    setState(() {
      readout = fmtLL(ll.latitude, ll.longitude);
      if (hit != null) {
        feature = hit;
        pinId = null;
      }
    });
    if (hit != null) store.track('item', 'maps', hit.name);
  }

  Iterable<GeoFeature> _visibleFeatures() sync* {
    for (final e in layers.entries) {
      if (layerOn[e.key] != false) yield* e.value;
    }
  }

  Color _fill(GeoFeature f) {
    if (f.kind == 'lake') return K.river.withValues(alpha: 0.8);
    if (f.kind == 'zone') {
      return (f.name.contains('Upper') ? K.zoneHigh : K.zoneLow).withValues(
        alpha: 0.45,
      );
    }
    return K.muted.withValues(alpha: 0.3);
  }

  Set<gm.Polygon> _googlePolygons() => {
    for (final f in _visibleFeatures())
      for (var i = 0; i < f.polygons.length; i++)
        gm.Polygon(
          polygonId: gm.PolygonId('${f.layer}_${f.name}_$i'),
          points: f.polygons[i]
              .map((p) => gm.LatLng(p.latitude, p.longitude))
              .toList(),
          fillColor: _fill(f),
          strokeColor: f.kind == 'lake'
              ? K.river
              : (f.kind == 'boundary' ? K.gold : Colors.transparent),
          strokeWidth: f.kind == 'boundary' ? 3 : 1,
          consumeTapEvents: true,
          onTap: () => setState(() {
            feature = f;
            pinId = null;
            readout = f.name;
          }),
        ),
  };

  Set<gm.Polyline> _googleLines() => {
    for (final f in _visibleFeatures())
      for (var i = 0; i < f.lines.length; i++)
        gm.Polyline(
          polylineId: gm.PolylineId('${f.layer}_${f.name}_$i'),
          points: f.lines[i]
              .map((p) => gm.LatLng(p.latitude, p.longitude))
              .toList(),
          color: f.kind == 'boundary' ? K.gold : K.river,
          width: f.kind == 'boundary' ? 4 : 3,
          consumeTapEvents: true,
          onTap: () => setState(() {
            feature = f;
            pinId = null;
            readout = f.name;
          }),
        ),
  };

  Set<gm.Marker> _googleMarkers() => {
    for (final p in pins)
      if (p['lat'] is num && p['lng'] is num)
        gm.Marker(
          markerId: gm.MarkerId(str(p['id'])),
          position: gm.LatLng(
            asNum(p['lat']).toDouble(),
            asNum(p['lng']).toDouble(),
          ),
          infoWindow: gm.InfoWindow(
            title: str(p['name']),
            snippet: str(p['about']),
          ),
          icon: gm.BitmapDescriptor.defaultMarkerWithHue(
            pinId == str(p['id'])
                ? gm.BitmapDescriptor.hueOrange
                : str(p['group']) == 'Wetland'
                ? gm.BitmapDescriptor.hueAzure
                : gm.BitmapDescriptor.hueOrange,
          ),
          onTap: () => selectPin(str(p['id']), move: false),
        ),
  };

  void _zoom(double dz) {
    try {
      mc?.animateCamera(gm.CameraUpdate.zoomBy(dz));
    } catch (_) {}
  }

  void _reset() {
    try {
      mc?.animateCamera(
        gm.CameraUpdate.newLatLngBounds(
          gm.LatLngBounds(
            southwest: gm.LatLng(boundsOf(view).south, boundsOf(view).west),
            northeast: gm.LatLng(boundsOf(view).north, boundsOf(view).east),
          ),
          28,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final title = str(asMap(asMap(maps['views'])[view])['title']);
    final groups = view == 'park' ? ['Park'] : ['Wetland', 'Town'];
    final sel = pinById(pinId);

    final mapWidget = gm.GoogleMap(
      initialCameraPosition: gm.CameraPosition(
        target: gm.LatLng(
          boundsOf(view).center.latitude,
          boundsOf(view).center.longitude,
        ),
        zoom: 11.0,
      ),
      minMaxZoomPreference: const gm.MinMaxZoomPreference(8, 17),
      mapType: gm.MapType.satellite,
      myLocationButtonEnabled: false,
      myLocationEnabled: false,
      compassEnabled: true,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      buildingsEnabled: true,
      trafficEnabled: false,
      onMapCreated: (controller) {
        mc = controller;
        if (widget.pin != null) Future.microtask(() => selectPin(widget.pin!));
        Future.delayed(const Duration(milliseconds: 250), _reset);
      },
      onTap: (point) => onTap(LatLng(point.latitude, point.longitude)),
      onCameraMove: (position) {
        final z = position.zoom, lat = position.target.latitude;
        if ((z - zoom).abs() > 0.05 || (lat - centerLat).abs() > 0.01) {
          zoom = z;
          centerLat = lat;
        }
      },
      markers: layerOn['_pins'] != false ? _googleMarkers() : <gm.Marker>{},
      polygons: ready ? _googlePolygons() : <gm.Polygon>{},
      polylines: ready ? _googleLines() : <gm.Polyline>{},
    );

    Widget mapPanel() => ClipRRect(
      borderRadius: BorderRadius.circular(Sz.f(12)),
      child: Stack(
        children: [
          Positioned.fill(child: mapWidget),
          Positioned(
            left: Sz.f(12),
            top: Sz.f(12),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sz.f(10),
                vertical: Sz.f(7),
              ),
              decoration: BoxDecoration(
                color: K.ink0.withValues(alpha: 0.88),
                border: Border.all(color: K.line),
                borderRadius: BorderRadius.circular(Sz.f(8)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.my_location, size: Sz.f(13), color: K.gold),
                  SizedBox(width: Sz.f(6)),
                  Text(readout, style: tBody(9)),
                ],
              ),
            ),
          ),
          Positioned(
            right: Sz.f(12),
            top: Sz.f(12),
            child: Container(
              padding: EdgeInsets.all(Sz.f(5)),
              decoration: BoxDecoration(
                color: K.ink0.withValues(alpha: 0.9),
                border: Border.all(color: K.line),
                borderRadius: BorderRadius.circular(Sz.f(10)),
              ),
              child: Column(
                children: [
                  _MapBtn(Icons.add, () => _zoom(1)),
                  SizedBox(height: Sz.f(6)),
                  _MapBtn(Icons.remove, () => _zoom(-1)),
                  SizedBox(height: Sz.f(6)),
                  _MapBtn(Icons.my_location, _reset),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    Widget explorerOverlay() => Positioned(
      left: Sz.f(12),
      right: Sz.f(12),
      bottom: Sz.f(12),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.fromLTRB(Sz.f(13), Sz.f(8), Sz.f(13), Sz.f(13)),
          decoration: BoxDecoration(
            color: K.ink0.withValues(alpha: 0.84),
            border: Border.all(
              color: K.chinar.withValues(alpha: 0.38),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(Sz.f(22)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    setState(() => explorerCollapsed = !explorerCollapsed),
                onVerticalDragUpdate: (details) {
                  if (details.delta.dy > 5 && !explorerCollapsed) {
                    setState(() => explorerCollapsed = true);
                  } else if (details.delta.dy < -5 && explorerCollapsed) {
                    setState(() => explorerCollapsed = false);
                  }
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: Sz.f(3)),
                  child: Center(
                    child: Container(
                      width: Sz.f(36),
                      height: Sz.f(4),
                      decoration: BoxDecoration(
                        color: K.muted.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: Sz.f(10)),
              Row(
                children: [
                  Container(
                    width: Sz.f(38),
                    height: Sz.f(38),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          K.chinar.withValues(alpha: 0.28),
                          K.chinar.withValues(alpha: 0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: K.chinar.withValues(alpha: 0.22),
                      ),
                      borderRadius: BorderRadius.circular(Sz.f(13)),
                    ),
                    child: Icon(
                      feature != null
                          ? Icons.layers_rounded
                          : Icons.explore_rounded,
                      color: K.chinar,
                      size: Sz.f(21),
                    ),
                  ),
                  SizedBox(width: Sz.f(10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MAP EXPLORER', style: tEyebrow()),
                        SizedBox(height: Sz.f(2)),
                        Text(
                          feature?.name ??
                              (sel == null
                                  ? 'Explore Dachigam'
                                  : str(sel['name'])),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tDisplay(16),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sz.f(9),
                      vertical: Sz.f(6),
                    ),
                    decoration: BoxDecoration(
                      color: K.chinar.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: K.chinar.withValues(alpha: 0.24),
                      ),
                    ),
                    child: Text(
                      '${pins.where((p) => groups.contains(str(p['group']))).length} places',
                      style: tBody(
                        8.5,
                        color: K.chinar,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: explorerCollapsed
                        ? 'Expand Map Explorer'
                        : 'Collapse Map Explorer',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: Sz.f(30),
                      height: Sz.f(30),
                    ),
                    icon: Icon(
                      explorerCollapsed
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: K.chinar,
                      size: Sz.f(21),
                    ),
                    onPressed: () =>
                        setState(() => explorerCollapsed = !explorerCollapsed),
                  ),
                  if (sel != null || feature != null) ...[
                    SizedBox(width: Sz.f(3)),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints.tightFor(
                        width: Sz.f(28),
                        height: Sz.f(28),
                      ),
                      icon: Icon(
                        Icons.close_rounded,
                        color: K.muted,
                        size: Sz.f(17),
                      ),
                      onPressed: () => setState(() {
                        pinId = null;
                        feature = null;
                      }),
                    ),
                  ],
                ],
              ),
              if (!explorerCollapsed) ...[
                SizedBox(height: Sz.f(10)),
                // Selected place summary: a compact translucent card that leaves the map visible.
                Container(
                  padding: EdgeInsets.all(Sz.f(10)),
                  decoration: BoxDecoration(
                    color: K.ink1.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(Sz.f(15)),
                    border: Border.all(color: K.line.withValues(alpha: 0.78)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: Sz.f(43),
                        height: Sz.f(43),
                        decoration: BoxDecoration(
                          color: K.chinar.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(Sz.f(12)),
                        ),
                        child: Icon(
                          feature != null
                              ? (feature!.kind == 'lake'
                                    ? Icons.water_rounded
                                    : Icons.layers_rounded)
                              : (sel != null && str(sel['group']) == 'Wetland'
                                    ? Icons.waves_rounded
                                    : Icons.park_rounded),
                          color: K.chinar,
                          size: Sz.f(23),
                        ),
                      ),
                      SizedBox(width: Sz.f(10)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feature != null
                                  ? feature!.kind.toUpperCase()
                                  : (sel == null
                                        ? 'DISCOVER THE PARK'
                                        : str(sel['kind']).toUpperCase()),
                              style: tBody(
                                8,
                                color: K.chinar,
                                weight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: Sz.f(3)),
                            Text(
                              feature?.name ??
                                  (sel == null
                                      ? 'Select a place on the map'
                                      : str(sel['name'])),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tDisplay(14),
                            ),
                            SizedBox(height: Sz.f(3)),
                            Text(
                              feature != null
                                  ? (str(feature!.props['about']).isEmpty
                                        ? 'Map feature selected'
                                        : str(feature!.props['about']))
                                  : (sel == null
                                        ? 'Tap a marker or choose a location below'
                                        : str(sel['about'])),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tBody(9, color: K.muted),
                            ),
                            if (sel != null) ...[
                              SizedBox(height: Sz.f(4)),
                              Text(
                                fmtLL(
                                  pinLL(sel).latitude,
                                  pinLL(sel).longitude,
                                ),
                                style: tBody(8.5, color: K.river),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: Sz.f(5)),
                      Container(
                        width: Sz.f(34),
                        height: Sz.f(34),
                        decoration: BoxDecoration(
                          color: K.chinar.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: K.chinar.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Icon(
                          Icons.north_east_rounded,
                          color: K.chinar,
                          size: Sz.f(17),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: Sz.f(11)),
                Row(
                  children: [
                    Expanded(child: Text('EXPLORE NEARBY', style: tEyebrow())),
                    Icon(Icons.swipe_rounded, size: Sz.f(13), color: K.muted),
                    SizedBox(width: Sz.f(4)),
                    Text('Swipe', style: tBody(8, color: K.muted)),
                  ],
                ),
                SizedBox(height: Sz.f(7)),
                SizedBox(
                  height: Sz.f(58),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final p in pins.where(
                        (p) => groups.contains(str(p['group'])),
                      ))
                        Padding(
                          padding: EdgeInsets.only(right: Sz.f(7)),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(Sz.f(13)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(Sz.f(13)),
                              onTap: () => selectPin(str(p['id'])),
                              child: Container(
                                width: Sz.f(132),
                                padding: EdgeInsets.symmetric(
                                  horizontal: Sz.f(9),
                                  vertical: Sz.f(7),
                                ),
                                decoration: BoxDecoration(
                                  color: pinId == str(p['id'])
                                      ? K.chinar.withValues(alpha: 0.17)
                                      : K.ink1.withValues(alpha: 0.54),
                                  border: Border.all(
                                    color: pinId == str(p['id'])
                                        ? K.chinar
                                        : K.line.withValues(alpha: 0.85),
                                  ),
                                  borderRadius: BorderRadius.circular(Sz.f(13)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: Sz.f(29),
                                      height: Sz.f(29),
                                      decoration: BoxDecoration(
                                        color:
                                            (str(p['group']) == 'Wetland'
                                                    ? K.river
                                                    : K.chinar)
                                                .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(
                                          Sz.f(9),
                                        ),
                                      ),
                                      child: Icon(
                                        str(p['group']) == 'Wetland'
                                            ? Icons.waves_rounded
                                            : Icons.park_rounded,
                                        size: Sz.f(16),
                                        color: str(p['group']) == 'Wetland'
                                            ? K.river
                                            : K.chinar,
                                      ),
                                    ),
                                    SizedBox(width: Sz.f(7)),
                                    Expanded(
                                      child: Text(
                                        str(p['name']),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: tBody(
                                          9.5,
                                          color: K.text,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(Sz.f(10), Sz.f(6), Sz.f(10), 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(Sz.f(10)),
            decoration: BoxDecoration(
              color: K.ink1,
              border: Border.all(color: K.line),
              borderRadius: BorderRadius.circular(Sz.f(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Container(
                    //   width: Sz.f(34),
                    //   height: Sz.f(34),
                    //   decoration: BoxDecoration(
                    //     color: K.chinar.withValues(alpha: 0.16),
                    //     borderRadius: BorderRadius.circular(Sz.f(11)),
                    //   ),
                    //   child: Icon(
                    //     Icons.map_outlined,
                    //     color: K.chinar,
                    //     size: Sz.f(20),
                    //   ),
                    // ),
                   // SizedBox(width: Sz.f(8)),
                    // Expanded(
                    //   child: Column(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       Text('DACHIGAM NATIONAL PARK', style: tEyebrow()),
                    //       Text(
                    //         title.isEmpty ? 'Interactive GIS Map' : title,
                    //         style: tDisplay(18),
                    //       ),
                    //     ],
                    //   ),
                    // ),

                  ],
                ),
                SizedBox(height: Sz.f(0)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TabsBar(
                      items: const [
                        ['park', 'Dachigam National Park'],
                        ['wetlands', 'Wetlands of the valley'],
                      ],
                      selected: view,
                      onSelect: (v) {
                        setState(() {
                          view = v;
                          pinId = null;
                          feature = null;
                        });
                        _reset();
                      },
                    ),
                    // Container(
                    //   padding: EdgeInsets.symmetric(
                    //     horizontal: Sz.f(9),
                    //     vertical: Sz.f(6),
                    //   ),
                    //   decoration: BoxDecoration(
                    //     color: K.chinar.withValues(alpha: 0.12),
                    //     borderRadius: BorderRadius.circular(Sz.f(20)),
                    //   ),
                    //   child: Row(
                    //     mainAxisSize: MainAxisSize.min,
                    //     children: [
                    //       // Container(
                    //       //   width: Sz.f(7),
                    //       //   height: Sz.f(7),
                    //       //   decoration: const BoxDecoration(
                    //       //     color: K.chinar,
                    //       //     shape: BoxShape.circle,
                    //       //   ),
                    //       // ),
                    //       // SizedBox(width: Sz.f(5)),
                    //       // Text(
                    //       //   !ready ? 'LOADING GIS' : 'GOOGLE MAPS',
                    //       //   style: tBody(
                    //       //     8,
                    //       //     color: K.chinar,
                    //       //     weight: FontWeight.w700,
                    //       //   ),
                    //       // ),
                    //     ],
                    //   ),
                    // ),
                  ],
                ),
                SizedBox(height: Sz.f(5)),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ChipRow([
                    ChipBtn('Terrain map', on: true, onTap: () {}),
                    for (final l in layerCfg)
                      ChipBtn(
                        str(l['name']),
                        on: layerOn[str(l['id'])] != false,
                        onTap: () => setState(
                          () => layerOn[str(l['id'])] =
                              layerOn[str(l['id'])] == false,
                        ),
                      ),
                    ChipBtn(
                      'Places',
                      on: layerOn['_pins'] != false,
                      onTap: () => setState(
                        () => layerOn['_pins'] = layerOn['_pins'] == false,
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
          SizedBox(height: Sz.f(8)),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: mapPanel()),
                explorerOverlay(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pinCard(Map<String, dynamic>? p) {
    if (p == null) {
      return Panel(
        child: Text(
          'Tap a marker, a river, a lake or a zone on the map to see details here.',
          style: tBody(10, color: K.muted),
        ),
      );
    }
    Map<String, dynamic>? att;
    for (final a in store.list('attractions')) {
      if (str(a['pin']) == str(p['id'])) att = a;
    }
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(str(p['kind']).toUpperCase(), style: tEyebrow()),
          Text(str(p['name']), style: tDisplay(16)),
          SizedBox(height: Sz.f(4)),
          Text(str(p['about']), style: tBody(11)),
          SizedBox(height: Sz.f(4)),
          Text(
            fmtLL(pinLL(p).latitude, pinLL(p).longitude),
            style: tBody(9, color: K.muted),
          ),
          if (att != null) ...[
            SizedBox(height: Sz.f(8)),
            Btn(
              'More about this place',
              icon: Icons.chevron_right,
              onTap: () => go(
                AttractionScreen(id: str(att!['id'])),
                'attraction',
                str(att['id']),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _featureCard(GeoFeature f) {
    const labels = {
      'boundary': 'Boundary',
      'zone': 'Zone',
      'river': 'River',
      'lake': 'Lake',
    };
    final p = f.props;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text((labels[f.kind] ?? f.kind).toUpperCase(), style: tEyebrow()),
          Text(f.name, style: tDisplay(16)),
          if (str(p['about']).isNotEmpty) ...[
            SizedBox(height: Sz.f(4)),
            Text(str(p['about']), style: tBody(11)),
          ],
          SizedBox(height: Sz.f(6)),
          KV([
            if (p['area_km2'] != null) ['Area', 'about ${p['area_km2']} km²'],
            [
              'Accuracy',
              str(p['accuracy']).isEmpty ? 'not stated' : str(p['accuracy']),
            ],
            [
              'Source',
              str(p['source']).isEmpty ? 'not stated' : str(p['source']),
            ],
          ]),
        ],
      ),
    );
  }
}

class _PinWidget extends StatelessWidget {
  final String name, group;
  final bool selected, showLabel;

  const _PinWidget({
    required this.name,
    required this.group,
    required this.selected,
    required this.showLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? K.gold
        : (group == 'Wetland'
              ? K.river
              : (group == 'Town' ? K.muted : K.chinar));
    final d = group == 'Town' ? Sz.f(10) : Sz.f(16);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: d,
          height: d,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: K.text, width: 2.5),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
          ),
        ),
        if (showLabel)
          Positioned(
            top: Sz.f(28) + d / 2,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sz.f(4),
                vertical: Sz.f(1),
              ),
              decoration: BoxDecoration(
                color: K.ink0.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(Sz.f(3)),
              ),
              child: Text(
                name,
                style: tBody(
                  7.5,
                  weight: FontWeight.w700,
                  color: selected ? K.gold : K.text,
                ),
                maxLines: 1,
              ),
            ),
          ),
      ],
    );
  }
}

class _MapBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) => Material(
    color: K.ink1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Sz.f(6)),
      side: const BorderSide(color: K.line),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(Sz.f(6)),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(Sz.f(6)),
        child: Icon(icon, size: Sz.f(18), color: K.text),
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget item(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: Sz.f(4)),
        Text(label, style: tBody(9, color: K.muted)),
      ],
    );
    Widget box(Color c, {Color? border}) => Container(
      width: Sz.f(14),
      height: Sz.f(8),
      decoration: BoxDecoration(
        color: c,
        border: border == null ? null : Border.all(color: border, width: 2),
        borderRadius: BorderRadius.circular(2),
      ),
    );
    Widget dot(Color c) => Container(
      width: Sz.f(9),
      height: Sz.f(9),
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: K.text, width: 1.5),
      ),
    );
    return Wrap(
      spacing: Sz.f(10),
      runSpacing: Sz.f(4),
      children: [
        item(box(Colors.transparent, border: K.gold), 'Park boundary'),
        item(box(K.zoneLow), 'Lower zone'),
        item(box(K.zoneHigh), 'Upper zone'),
        item(box(K.river), 'River or lake'),
        item(dot(K.chinar), 'Place'),
        item(dot(K.river), 'Wetland'),
      ],
    );
  }
}
