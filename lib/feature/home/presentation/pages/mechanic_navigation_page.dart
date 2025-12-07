import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';

import '../../../chat/presentation/pages/chat_page.dart';

class MechanicNavigationPage extends StatefulWidget {
  final Map<String, dynamic> request;

  const MechanicNavigationPage({super.key, required this.request});

  @override
  State<MechanicNavigationPage> createState() => _MechanicNavigationPageState();
}

class _MechanicNavigationPageState extends State<MechanicNavigationPage> {
  GoogleMapController? mapController;
  Position? mechanicPos;

  List<LatLng> polylineCoords = [];
  late PolylinePoints polylinePoints;

  String distanceKm = "–";
  int durationMin = 0;

  StreamSubscription<Position>? gpsStream;
  bool calculatingRoute = false;

  late final double destLat;
  late final double destLng;

  @override
  void initState() {
    super.initState();

    destLat = double.parse(widget.request["lat"].toString());
    destLng = double.parse(widget.request["lng"].toString());

    polylinePoints = PolylinePoints(
      apiKey: "AIzaSyBXv1NijoLfRFR-oWDFVn_6nC1wKI4LQZQ",
    );

    _startGPS();
  }

  @override
  void dispose() {
    gpsStream?.cancel();
    mapController?.dispose();
    super.dispose();
  }

  // ================= GPS =================
  Future<void> _startGPS() async {
    await Geolocator.requestPermission();
    mechanicPos = await Geolocator.getCurrentPosition();

    setState(() {});
    _calculateDistance();
    _calculateRoute();

    gpsStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 8,
          ),
        ).listen((pos) {
          mechanicPos = pos;

          mapController?.animateCamera(
            CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)),
          );

          _calculateDistance();
          _calculateRoute();

          setState(() {});
        });
  }

  void _calculateDistance() {
    if (mechanicPos == null) return;

    final meters = Geolocator.distanceBetween(
      mechanicPos!.latitude,
      mechanicPos!.longitude,
      destLat,
      destLng,
    );

    distanceKm = (meters / 1000).toStringAsFixed(2);
    durationMin = ((meters / 1000) / 0.66).round();
  }

  Future<void> _calculateRoute() async {
    if (mechanicPos == null || calculatingRoute) return;

    calculatingRoute = true;

    final origin = PointLatLng(mechanicPos!.latitude, mechanicPos!.longitude);
    final dest = PointLatLng(destLat, destLng);

    final result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: origin,
        destination: dest,
        mode: TravelMode.driving,
      ),
    );

    if (mounted && result.points.isNotEmpty) {
      polylineCoords = result.points
          .map((p) => LatLng(p.latitude, p.longitude))
          .toList();
      setState(() {});
    }

    calculatingRoute = false;
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (mechanicPos == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final driverPos = LatLng(destLat, destLng);

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(mechanicPos!.latitude, mechanicPos!.longitude),
              zoom: 16,
            ),
            onMapCreated: (c) => mapController = c,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            markers: {
              Marker(
                markerId: const MarkerId("driver"),
                position: driverPos,
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed,
                ),
              ),
            },
            polylines: {
              Polyline(
                polylineId: const PolylineId("route"),
                width: 6,
                color: const Color(0xFF235FE8),
                points: polylineCoords,
              ),
            },
          ),

          Positioned(top: 50, left: 16, right: 16, child: _topCard()),

          Positioned(bottom: 0, left: 0, right: 0, child: _bottomPanel()),
        ],
      ),
    );
  }

  // ================= TARJETA SUPERIOR =================
  Widget _topCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF235FE8), Color(0xFF1A3FC4)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.request["address"] ?? "Ubicación del cliente",
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= PANEL INFERIOR =================
  Widget _bottomPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 56),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _info("Distancia", "$distanceKm km"),
              _info("Tiempo", "$durationMin min"),
            ],
          ),

          const SizedBox(height: 22),

          // ================= BOTÓN CHAT =================
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                      chatUuid: widget.request["chatUuid"],
                      driverUuid: widget.request["driverUuid"],
                      mechanicUuid: widget.request["mechanicUuid"],
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text("Abrir chat con el conductor"),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF235FE8),
                side: const BorderSide(color: Color(0xFF235FE8), width: 2),
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ================= BOTÓN LLEGADA =================
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.check_circle_outline, color: Color(0xFFFFFFFF),),
              label: const Text("Llegué a la ubicación", style: TextStyle(color: Color(0xFFFFFFFF)),),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF235FE8),
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFFFFFF)
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= INFO =================
  Widget _info(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }
}
