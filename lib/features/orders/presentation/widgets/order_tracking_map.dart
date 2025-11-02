import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:palmers/features/orders/domain/entities/order_tracking_entity.dart';
import 'package:palmers/core/utils/app_logger.dart';

class OrderTrackingMap extends StatefulWidget {
  final LocationEntity storeLocation;
  final AddressTrackingEntity? userAddress;
  final String orderStatus;
  final ValueChanged<String>? onStatusChanged;
  const OrderTrackingMap({
    super.key,
    required this.storeLocation,
    this.userAddress,
    required this.orderStatus,
    this.onStatusChanged,
  });
  @override
  State<OrderTrackingMap> createState() => _OrderTrackingMapState();
}

class _OrderTrackingMapState extends State<OrderTrackingMap>
    with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  Timer? _userInteractionTimer;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;
  Timer? _deliveryTimer;
  Timer? _statusUpdateTimer;
  List<LatLng> _fullRoutePoints = [];
  List<LatLng> _traveledPoints = [];
  int _currentRouteIndex = 0;
  double _animationProgress = 0.0;
  bool _deliveryStarted = false;
  bool _deliveryCompleted = false;
  String _currentStatus = '';
  String _previousStatus = '';
  Marker? _courierMarker;
  Marker? _storeMarker;
  Marker? _homeMarker;
  BitmapDescriptor? _storeIcon;
  BitmapDescriptor? _homeIcon;
  BitmapDescriptor? _courierIcon;
  BitmapDescriptor? _courierMovingIcon;
  double _currentZoom = 13.0;
  @override
  void initState() {
    super.initState();
    _currentStatus = widget.orderStatus;
    _previousStatus = widget.orderStatus;
    _setupAnimations();
    _loadCustomIcons();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _deliveryTimer?.cancel();
    _statusUpdateTimer?.cancel();
    super.dispose();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  Future<void> _loadCustomIcons() async {
    try {
      _storeIcon = await _createCustomMarkerIcon(
        Colors.blue,
        Icons.store,
        'Toko',
      );
      _homeIcon = await _createCustomMarkerIcon(
        Colors.green,
        Icons.home,
        'Rumah',
      );
      _courierIcon = await _createCustomMarkerIcon(
        Colors.orange,
        Icons.delivery_dining,
        'Kurir',
      );
      _courierMovingIcon = await _createCustomMarkerIcon(
        Colors.red,
        Icons.delivery_dining,
        'Kurir',
        isMoving: true,
      );
      if (mounted) {
        setState(() {});
        _fadeController.forward();
      }
    } catch (e) {
      AppLogger.error('Error loading custom icons: $e');
      _setDefaultIcons();
    }
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon(
    Color color,
    IconData icon,
    String label, {
    bool isMoving = false,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const double size = 100.0;
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(
      const Offset(size / 2, size / 2 + 2),
      size / 2 - 5,
      shadowPaint,
    );
    final mainPaint = Paint()
      ..color = isMoving ? color.withOpacity(0.9) : color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - 10,
      mainPaint,
    );
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - 10,
      borderPaint,
    );
    final iconPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 30,
          fontFamily: icon.fontFamily,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    iconPainter.layout();
    iconPainter.paint(
      canvas,
      Offset((size - iconPainter.width) / 2, (size - iconPainter.height) / 2),
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  }

  void _setDefaultIcons() {
    _storeIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueBlue,
    );
    _homeIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueGreen,
    );
    _courierIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueOrange,
    );
    _courierMovingIcon = BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueRed,
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    if (widget.userAddress == null) return;
    final storeLatLng = LatLng(
      widget.storeLocation.lat,
      widget.storeLocation.lng,
    );
    final userLatLng = LatLng(
      widget.userAddress!.latitude ?? 0.0,
      widget.userAddress!.longitude ?? 0.0,
    );
    _fullRoutePoints = await _generateRealisticRoute(storeLatLng, userLatLng);
    _traveledPoints = [_fullRoutePoints.first];
    _storeMarker = Marker(
      markerId: const MarkerId('store'),
      position: storeLatLng,
      infoWindow: const InfoWindow(
        title: 'Lokasi Toko',
        snippet: 'Pesanan dimulai dari sini',
      ),
      icon: _storeIcon ?? BitmapDescriptor.defaultMarker,
      onTap: () => _showMarkerInfo('Lokasi Toko', 'Pesanan dimulai dari sini'),
    );
    _homeMarker = Marker(
      markerId: const MarkerId('home'),
      position: userLatLng,
      infoWindow: const InfoWindow(
        title: 'Alamat Pengiriman',
        snippet: 'Tujuan pesanan Anda',
      ),
      icon: _homeIcon ?? BitmapDescriptor.defaultMarker,
      onTap: () => _showMarkerInfo('Alamat Pengiriman', 'Tujuan pesanan Anda'),
    );
    _markers = {_storeMarker!, _homeMarker!};
    _createRoutePolylines();
    await _fitMarkersInView([storeLatLng, userLatLng]);
    if (_shouldStartDeliverySimulation()) {
      _startDeliverySimulationWithDelay();
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<List<LatLng>> _generateRealisticRoute(LatLng start, LatLng end) async {
    final points = <LatLng>[];
    const int segments = 3;
    const int pointsPerSegment = 30;
    final waypoints = <LatLng>[];
    for (int i = 1; i < segments; i++) {
      final ratio = i / segments;
      final lat = start.latitude + (end.latitude - start.latitude) * ratio;
      final lng = start.longitude + (end.longitude - start.longitude) * ratio;
      final randomLat = lat + (math.Random().nextDouble() - 0.5) * 0.003;
      final randomLng = lng + (math.Random().nextDouble() - 0.5) * 0.003;
      waypoints.add(LatLng(randomLat, randomLng));
    }
    final allPoints = [start, ...waypoints, end];
    for (int i = 0; i < allPoints.length - 1; i++) {
      final currentPoint = allPoints[i];
      final nextPoint = allPoints[i + 1];
      for (int j = 0; j < pointsPerSegment; j++) {
        final t = j / pointsPerSegment;
        final lat =
            currentPoint.latitude +
            (nextPoint.latitude - currentPoint.latitude) * t;
        final lng =
            currentPoint.longitude +
            (nextPoint.longitude - currentPoint.longitude) * t;
        final curve = math.sin(t * math.pi) * 0.0005;
        points.add(LatLng(lat + curve, lng + curve * 0.5));
      }
    }
    points.add(end);
    return points;
  }

  void _createRoutePolylines() {
    _polylines = {
      Polyline(
        polylineId: const PolylineId('full_route'),
        points: _fullRoutePoints,
        color: Colors.grey.withOpacity(0.5),
        width: 4,
        patterns: [PatternItem.dash(15), PatternItem.gap(10)],
      ),
      Polyline(
        polylineId: const PolylineId('traveled_path'),
        points: _traveledPoints,
        color: Colors.blue,
        width: 6,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    };
  }

  Future<void> _fitMarkersInView(List<LatLng> points) async {
    if (points.isEmpty) return;
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;
    for (final point in points) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }
    const padding = 0.01;
    minLat -= padding;
    maxLat += padding;
    minLng -= padding;
    maxLng += padding;
    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    await _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 120.0),
    );
  }

  void _onCameraMoveStarted() {
    _userInteractionTimer?.cancel();
    _userInteractionTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) {
        setState(() {});
      }
    });
    if (mounted) {
      setState(() {});
    }
  }

  void _onCameraIdle() {
    _userInteractionTimer?.cancel();
    _userInteractionTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _followCourier() {
    if (_courierMarker != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _courierMarker!.position, zoom: 16),
        ),
      );
      setState(() {});
    }
  }

  void _fitAllMarkers() async {
    if (_mapController == null) return;
    final positions = <LatLng>[];
    positions.add(LatLng(widget.storeLocation.lat, widget.storeLocation.lng));
    if (widget.userAddress != null) {
      positions.add(
        LatLng(
          widget.userAddress!.latitude ?? 0,
          widget.userAddress!.longitude ?? 0,
        ),
      );
    }
    if (_courierMarker != null) {
      positions.add(_courierMarker!.position);
    }
    await _fitMarkersInView(positions);
    _userInteractionTimer?.cancel();
    _userInteractionTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {});
      }
    });
    setState(() {});
  }

  void _zoomIn() async {
    if (_mapController == null) return;
    _currentZoom = math.min(_currentZoom + 1, 20.0);
    await _mapController!.animateCamera(CameraUpdate.zoomTo(_currentZoom));
  }

  void _zoomOut() async {
    if (_mapController == null) return;
    _currentZoom = math.max(_currentZoom - 1, 1.0);
    await _mapController!.animateCamera(CameraUpdate.zoomTo(_currentZoom));
  }

  void _onCameraMove(CameraPosition position) {
    _currentZoom = position.zoom;
  }

  bool _shouldStartDeliverySimulation() {
    final status = _currentStatus.toLowerCase();
    return status.contains('processing') ||
        status.contains('shipped') ||
        status.contains('delivery') ||
        status.contains('menuju') ||
        status.contains('dikirim');
  }

  void _startDeliverySimulationWithDelay() {
    Timer(const Duration(seconds: 2), () {
      if (mounted && !_deliveryStarted) {
        _startDeliverySimulation();
      }
    });
  }

  void _startDeliverySimulation() {
    if (_fullRoutePoints.isEmpty || _deliveryStarted) return;
    _deliveryStarted = true;
    _updateStatus('Kurir sedang menuju lokasimu');
    _courierMarker = Marker(
      markerId: const MarkerId('courier'),
      position: _fullRoutePoints.first,
      infoWindow: const InfoWindow(
        title: 'Kurir Anda',
        snippet: 'Sedang dalam perjalanan',
      ),
      icon:
          _courierMovingIcon ?? _courierIcon ?? BitmapDescriptor.defaultMarker,
      anchor: const Offset(0.5, 0.5),
    );
    _markers.add(_courierMarker!);
    _deliveryTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      _animateDeliverySmooth();
    });
    if (mounted) {
      setState(() {});
    }
  }

  void _animateDeliverySmooth() {
    if (_deliveryCompleted || _fullRoutePoints.isEmpty) {
      _deliveryTimer?.cancel();
      return;
    }
    const double speed = 0.3;
    _animationProgress += speed;
    if (_animationProgress >= _fullRoutePoints.length - 1) {
      _completeDelivery();
      return;
    }
    final int index = _animationProgress.floor();
    final double fraction = _animationProgress - index;
    final currentPoint = _fullRoutePoints[index];
    final nextPoint = index + 1 < _fullRoutePoints.length
        ? _fullRoutePoints[index + 1]
        : currentPoint;
    final newPosition = LatLng(
      currentPoint.latitude +
          (nextPoint.latitude - currentPoint.latitude) * fraction,
      currentPoint.longitude +
          (nextPoint.longitude - currentPoint.longitude) * fraction,
    );
    _courierMarker = _courierMarker!.copyWith(positionParam: newPosition);
    _traveledPoints = _fullRoutePoints.take(index + 2).toList();
    if (fraction > 0 && index + 1 < _fullRoutePoints.length) {
      _traveledPoints[_traveledPoints.length - 1] = newPosition;
    }
    _polylines.removeWhere((p) => p.polylineId.value == 'traveled_path');
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('traveled_path'),
        points: _traveledPoints,
        color: Colors.blue,
        width: 6,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    );
    _markers.removeWhere((marker) => marker.markerId.value == 'courier');
    _markers.add(_courierMarker!);
    _mapController?.animateCamera(CameraUpdate.newLatLng(newPosition));
    if (mounted) {
      setState(() {});
    }
  }

  void _completeDelivery() {
    _deliveryTimer?.cancel();
    _deliveryCompleted = true;
    final finalPosition = _fullRoutePoints.last;
    _courierMarker = Marker(
      markerId: const MarkerId('courier'),
      position: finalPosition,
      infoWindow: const InfoWindow(
        title: 'Pesanan Tiba!',
        snippet: 'Delivery berhasil',
      ),
      icon: _courierIcon ?? BitmapDescriptor.defaultMarker,
    );
    _traveledPoints = List.from(_fullRoutePoints);
    _polylines.removeWhere((p) => p.polylineId.value == 'traveled_path');
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('traveled_path'),
        points: _traveledPoints,
        color: Colors.green,
        width: 6,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
      ),
    );
    _updateStatus('Pesanan Telah Tiba 🎉');
    _markers.removeWhere((marker) => marker.markerId.value == 'courier');
    _markers.add(_courierMarker!);
    _showDeliveryCompletedAnimation();
    if (mounted) {
      setState(() {});
    }
  }

  void _showDeliveryCompletedAnimation() {
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (timer.tick > 6) {
        timer.cancel();
        return;
      }
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _updateStatus(String newStatus) {
    if (_currentStatus != newStatus) {
      _previousStatus = _currentStatus;
      _currentStatus = newStatus;
      widget.onStatusChanged?.call(newStatus);
      if (mounted) {
        _fadeController.reset();
        _fadeController.forward();
      }
    }
  }

  void _showMarkerInfo(String title, String description) {
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.userAddress?.latitude == null ||
        widget.userAddress?.longitude == null) {
      return _buildNoAddressWidget();
    }
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        height: 350,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              GoogleMap(
                onMapCreated: _onMapCreated,
                onCameraMove: _onCameraMove,
                onCameraMoveStarted: _onCameraMoveStarted,
                onCameraIdle: _onCameraIdle,
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    widget.storeLocation.lat,
                    widget.storeLocation.lng,
                  ),
                  zoom: _currentZoom,
                ),
                markers: _markers,
                polylines: _polylines,
                mapType: MapType.normal,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                myLocationButtonEnabled: false,
                compassEnabled: true,
                trafficEnabled: false,
                buildingsEnabled: true,
                style: _getMapStyle(),
              ),
              _buildMapOverlay(),
              _buildZoomControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoAddressWidget() {
    return Container(
      height: 350,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) => Transform.scale(
                scale: _pulseAnimation.value,
                child: Icon(
                  Icons.location_off_rounded,
                  size: 48,
                  color: Colors.grey[400],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Alamat pengiriman tidak tersedia',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Map tracking tidak dapat ditampilkan',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapOverlay() {
    if (!_deliveryStarted || _deliveryCompleted) return const SizedBox.shrink();
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) => Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Live Tracking Aktif',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const Icon(Icons.visibility, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomControls() {
    return Positioned(
      top: 80,
      right: 16,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _zoomIn,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(25),
                        ),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 24,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                Container(height: 1, color: Colors.grey[300]),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _zoomOut,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(25),
                    ),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(25),
                        ),
                      ),
                      child: const Icon(
                        Icons.remove,
                        size: 24,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _fitAllMarkers,
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  width: 50,
                  height: 50,
                  child: const Icon(
                    Icons.center_focus_strong,
                    size: 20,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMapStyle() {
    return '''[
      {
        "featureType": "poi",
        "elementType": "labels",
        "stylers": [
          {
            "visibility": "off"
          }
        ]
      }
    ]''';
  }
}
