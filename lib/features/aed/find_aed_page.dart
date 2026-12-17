import 'package:material_ui/material_ui.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class AedLocation {
  final String id, name, addr;
  final dynamic lat, lng;

  AedLocation({
    required this.id,
    required this.name,
    required this.addr,
    required this.lat,
    required this.lng,
  });

  LatLng get location => LatLng(lat, lng);

  factory AedLocation.fromJson(Map<String, dynamic> j) => AedLocation(
        id: j['AEDID'],
        name: j['AED放置地點'],
        addr: j['AED地點描述'],
        lat: (x) {
          return x == null ? 0.0 : double.parse('$x');
        }(j['地點LAT']),
        lng: (x) {
          return x == null ? 0.0 : double.parse('$x');
        }(j['地點LNG']),
      );
}

class AedMapPage extends StatefulWidget {
  final dynamic position;

  const AedMapPage({super.key, required this.position});

  @override
  State<AedMapPage> createState() => _AedMapPageState();
}

class _AedMapPageState extends State<AedMapPage> {
  GoogleMapController? _mapCtrl;
  final Set<Marker> _markers = {};
  BitmapDescriptor? _aedIcon;
  List<AedLocation> _aedLocations = [];

  // --- Zoom‑aware clustering state ---
  double _currentZoom = 17; // keep in sync with initialCameraPosition
  // LatLng _currentCenter = const LatLng(25.021740778495772, 121.53511557424564);

  double _distanceInMeters(LatLng a, LatLng b) {
    return Geolocator.distanceBetween(
        a.latitude, a.longitude, b.latitude, b.longitude);
  }

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  // Loader
  Future<List<AedLocation>> loadAedList() async {
    final jsonStr = await rootBundle.loadString('assets/aed_locations.json');
    final List list = jsonDecode(jsonStr);

    final List<AedLocation> all =
        list.map((e) => AedLocation.fromJson(e)).toList();

    const double radiusMeters = 3000;

    final List<AedLocation> nearby = all.where((aed) {
      final aedPos = LatLng(aed.lat, aed.lng);
      final dist = _distanceInMeters(aedPos, widget.position);
      return dist <= radiusMeters;
    }).toList();

    return nearby;
  }

  Future<void> _prepare() async {
    // 載入自訂圖示（若失敗則 fallback 回預設紅色標記）
    _aedIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(24, 24)),
      'assets/icons/aed.png',
    );

    // 載入 AED 清單
    _aedLocations = await loadAedList();
    _updateMarkers();

    setState(() {});
  }

  // --- UI → Data flow ------------------------------------------------------
  Future<void> _updateMarkers() async {
    if (_aedLocations.isEmpty) return;

    final BitmapDescriptor aedClusterIcon = await BitmapDescriptor.asset(
      ImageConfiguration(size: Size(48, 48)),
      'assets/icons/aedcluster.png',
    );

    // 每 100 像素視為一個群集
    const double pixelThreshold = 100;

    // 地球曲率公式: https://developers.google.com/maps/documentation/javascript/overview#Zoomlevels
    final double metersPerPixel = 156543.03392 *
        math.cos(widget.position.latitude * math.pi / 180) /
        math.pow(2, _currentZoom);
    final double dynamicDistance = pixelThreshold * metersPerPixel;

    _markers.clear();
    final clusteredLocations =
        _clusterLocations(_aedLocations, dynamicDistance);

    for (final cluster in clusteredLocations) {
      if (cluster.length == 1) {
        final aed = cluster.first;
        _markers.add(
          Marker(
            markerId: MarkerId(aed.id),
            position: aed.location,
            icon: _aedIcon ??
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(title: aed.name, snippet: aed.addr),
          ),
        );
      } else {
        final latLngs = cluster.map((aed) => aed.location).toList();
        final center = _getCentroid(latLngs);
        _markers.add(
          Marker(
            markerId: MarkerId('cluster_${cluster.first.id}'),
            position: center,
            icon: aedClusterIcon,
            infoWindow: InfoWindow(
                title: 'Cluster (${cluster.length} AEDs)',
                snippet: 'Tap to zoom'),
            onTap: () {
              _mapCtrl?.animateCamera(
                CameraUpdate.newLatLngZoom(
                    center, _currentZoom + 2), // Zoom in 2 levels
              );
            },
          ),
        );
      }
    }
    setState(() {});
  }

  // Basic clustering logic (simple distance‑based clustering)
  List<List<AedLocation>> _clusterLocations(
      List<AedLocation> locations, double distanceMeters) {
    final clusters = <List<AedLocation>>[];
    final unvisited = List<AedLocation>.from(locations);

    while (unvisited.isNotEmpty) {
      final current = unvisited.removeAt(0);
      final cluster = [current];

      for (int i = 0; i < unvisited.length; i++) {
        final other = unvisited[i];
        final d = _dist(current.location, other.location);
        if (d < distanceMeters) {
          cluster.add(other);
          unvisited.removeAt(i);
          i--; // adjust index after removal
        }
      }
      clusters.add(cluster);
    }
    return clusters;
  }

  // Calculate the centroid of a list of LatLng points
  LatLng _getCentroid(List<LatLng> points) {
    double lat = 0;
    double lng = 0;
    for (final p in points) {
      lat += p.latitude;
      lng += p.longitude;
    }
    return LatLng(lat / points.length, lng / points.length);
  }

  double _dist(LatLng a, LatLng b) => Geolocator.distanceBetween(
      a.latitude, a.longitude, b.latitude, b.longitude);

  static const String noPoiMapStyle = '''
  [
    {
      "featureType": "poi",
      "elementType": "labels",
      "stylers": [
        { "visibility": "off" }
      ]
    }
  ]
  ''';

  // --- Build ----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('尋找 AED')),
      body: GoogleMap(
        style: noPoiMapStyle,
        initialCameraPosition: CameraPosition(
          target: widget.position,
          zoom: _currentZoom,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        buildingsEnabled: false,
        tiltGesturesEnabled: false,
        markers: _markers,
        onMapCreated: (ctrl) {
          _mapCtrl = ctrl;
        },
        onCameraMove: (cameraPosition) {
          _currentZoom = cameraPosition.zoom;
        },
        onCameraIdle: _updateMarkers,
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: const Text('最近 AED'),
        icon: const Icon(Icons.near_me),
        onPressed: _moveToNearestAed,
      ),
      // 讓 FAB 位於畫面左下角（start = 左、Float = 離底有預設 margin）
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  Future<void> _moveToNearestAed() async {
    final pos = await Geolocator.getCurrentPosition();
    final my = LatLng(pos.latitude, pos.longitude);

    // Find the nearest AED
    final nearest = _aedLocations.reduce(
        (a, b) => _dist(my, a.location) < _dist(my, b.location) ? a : b);

    _mapCtrl?.animateCamera(
      CameraUpdate.newLatLngZoom(nearest.location, _currentZoom),
    );

    // Automatically open infoWindow
    Future.delayed(const Duration(milliseconds: 300), () {
      _mapCtrl?.showMarkerInfoWindow(MarkerId(nearest.id));
    });
  }
}
