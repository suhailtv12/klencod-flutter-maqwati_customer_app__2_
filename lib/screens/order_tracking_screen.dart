import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  final String orderNumber;
  final Color primaryColor;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
    required this.orderNumber,
    required this.primaryColor,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  StreamSubscription? _orderSub;

  String _status = 'قيد الانتظار';
  String _driverName = 'جاري تعيين مندوب...';
  LatLng _customerLocation = const LatLng(14.5425, 49.1242);
  LatLng? _driverLocation;

  static const List<String> _steps = [
    'قيد الانتظار',
    'قيد التجهيز',
    'في الطريق',
    'تم التوصيل',
  ];

  @override
  void initState() {
    super.initState();
    _listenToOrder();
  }

  void _listenToOrder() {
    final supabase = Supabase.instance.client;
    _orderSub = supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', widget.orderId)
        .listen((rows) async {
      if (rows.isEmpty || !mounted) return;
      final order = rows.first;

      final cLat = (order['customer_lat'] as num?)?.toDouble();
      final cLng = (order['customer_lng'] as num?)?.toDouble();
      final dLat = (order['driver_lat'] as num?)?.toDouble();
      final dLng = (order['driver_lng'] as num?)?.toDouble();

      setState(() {
        _status = order['status']?.toString() ?? _status;
        _driverName = order['driver_name']?.toString() ?? _driverName;
        if (cLat != null && cLng != null) {
          _customerLocation = LatLng(cLat, cLng);
        }
        if (dLat != null && dLng != null) {
          _driverLocation = LatLng(dLat, dLng);
        }
      });

      if (_driverLocation != null && _mapController.isCompleted) {
        final ctrl = await _mapController.future;
        ctrl.animateCamera(CameraUpdate.newLatLng(_driverLocation!));
      }
    });
  }

  @override
  void dispose() {
    _orderSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = _steps.indexOf(_status).clamp(0, _steps.length - 1);
    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('customer'),
        position: _customerLocation,
        infoWindow: const InfoWindow(title: 'موقع التوصيل'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
      if (_driverLocation != null)
        Marker(
          markerId: const MarkerId('driver'),
          position: _driverLocation!,
          infoWindow: InfoWindow(title: 'المندوب: $_driverName'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'تتبع الطلب #${widget.orderNumber}',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
        ),
        backgroundColor: widget.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _driverLocation ?? _customerLocation,
              zoom: 14,
            ),
            markers: markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (c) {
              if (!_mapController.isCompleted) _mapController.complete(c);
            },
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 18,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: widget.primaryColor.withOpacity(0.12),
                        child: Icon(Icons.delivery_dining_rounded,
                            color: widget.primaryColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _status,
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: widget.primaryColor,
                              ),
                            ),
                            Text(
                              'المندوب: $_driverName',
                              style: GoogleFonts.cairo(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(_steps.length, (i) {
                      final done = i <= currentStep;
                      return Expanded(
                        child: Column(
                          children: [
                            Container(
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: done
                                    ? widget.primaryColor
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _steps[i],
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 10,
                                fontWeight:
                                    done ? FontWeight.w800 : FontWeight.w500,
                                color: done ? Colors.black87 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
