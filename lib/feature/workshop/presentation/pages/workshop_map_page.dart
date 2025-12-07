import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class WorkshopMapPage extends StatefulWidget {
  final String workshopName;
  const WorkshopMapPage({super.key, required this.workshopName});

  @override
  State<WorkshopMapPage> createState() => _WorkshopMapPageState();
}

class _WorkshopMapPageState extends State<WorkshopMapPage> {
  final Completer<GoogleMapController> _controller = Completer();

  String addressText = "Obteniendo dirección...";
  LatLng selectedLatLng = const LatLng(16.75, -93.12);

  @override
  void initState() {
    super.initState();
    _setInitialLocation();
  }

  Future<void> _setInitialLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      final pos = await Geolocator.getCurrentPosition();
      selectedLatLng = LatLng(pos.latitude, pos.longitude);
      _updateAddress(selectedLatLng);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_controller.isCompleted) {
        final controller = await _controller.future;
        controller.animateCamera(
          CameraUpdate.newLatLngZoom(selectedLatLng, 17),
        );
      }
    });
  }

  Future<void> _updateAddress(LatLng latLng) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );

      final p = placemarks.first;
      addressText =
          "${p.street?.isNotEmpty == true ? p.street : 'Sin calle'}, "
          "${p.subLocality ?? ''}, ${p.locality ?? ''}, ${p.administrativeArea ?? ''}";

      setState(() {});
    } catch (e) {
      addressText = "No se pudo obtener la dirección";
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🌎 MAPA
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: selectedLatLng,
              zoom: 16,
            ),
            onMapCreated: (controller) => _controller.complete(controller),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            onCameraMove: (position) {
              selectedLatLng = position.target;
            },
            onCameraIdle: () => _updateAddress(selectedLatLng),
          ),

          // 📍 PIN CENTRADO
          const Center(
            child: IgnorePointer(
              child: Icon(Icons.location_pin, color: Colors.red, size: 50),
            ),
          ),

          // 🧭 DIRECCIÓN FLOTANTE
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                    color: Colors.black.withOpacity(0.13),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.place, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      addressText,
                      style: const TextStyle(fontSize: 15),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 🔵 BOTÓN ABAJO FIJO
          Positioned(
            bottom: 20 + MediaQuery.of(context).padding.bottom,
            left: 20,
            right: 20,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    "address": addressText,
                    "lat": selectedLatLng.latitude,
                    "lng": selectedLatLng.longitude,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF235FE8),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  "Confirmar ubicación",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
