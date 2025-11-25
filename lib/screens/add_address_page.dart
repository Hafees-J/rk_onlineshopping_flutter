import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  GoogleMapController? mapController;
  LatLng? currentPosition;

  String addressLine = "";
  String city = "";
  String stateName = "";
  String postalCode = "";
  String country = "India";

  final doorCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  final landmarkCtrl = TextEditingController();

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentLocation();
  }

  // ------------------- GET CURRENT LOCATION -------------------
  Future<void> _loadCurrentLocation() async {
    await Geolocator.requestPermission();
    Position pos = await Geolocator.getCurrentPosition();

    currentPosition = LatLng(pos.latitude, pos.longitude);
    setState(() {});

    _reverseGeocode(pos.latitude, pos.longitude);
  }

  // ------------------- REVERSE GEOCODE -------------------
  Future<void> _reverseGeocode(double lat, double lng) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
    final p = placemarks.first;

    setState(() {
      addressLine = "${p.street}, ${p.subLocality}";
      city = p.locality ?? "";
      stateName = p.administrativeArea ?? "";
      postalCode = p.postalCode ?? "";
      country = p.country ?? "India";
    });
  }

  // Map drag update coordinates
  void _onCameraMove(CameraPosition ct) {
    currentPosition = ct.target;
  }

  // After drag complete → get address
  void _onCameraIdle() {
    if (currentPosition != null) {
      _reverseGeocode(
        currentPosition!.latitude,
        currentPosition!.longitude,
      );
    }
  }

  // ------------------- SAVE ADDRESS -------------------
  Future<void> _saveAddress() async {
    if (currentPosition == null) return;

    setState(() => isSaving = true);

    final api = Provider.of<ApiService>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final token = auth.service.accessToken!;

    final payload = {
      "address_line": addressLine,
      "city": city,
      "state": stateName,
      "postal_code": postalCode,
      "country": country,
      "is_default": true,
      "latitude": currentPosition!.latitude.toString(),
      "longitude": currentPosition!.longitude.toString(),
    };

    try {
      await api.postAddress(payload, token: token);

      Navigator.pop(context, true); // return success
    } catch (e) {
      print("Address save error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to save address")),
      );
    }

    setState(() => isSaving = false);
  }

  // -----------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Delivery Address")),

      bottomNavigationBar: SafeArea(
        child: GestureDetector(
          onTap: isSaving ? null : _saveAddress,
          child: Container(
            height: 55,
            color: Colors.orange,
            child: Center(
              child: isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "SAVE ADDRESS & PROCEED",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
            ),
          ),
        ),
      ),

      body: currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                // ------------------- MAP -------------------
                SizedBox(
                  height: 250,
                  child: Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: currentPosition!,
                          zoom: 16,
                        ),
                        myLocationEnabled: true,
                        onMapCreated: (c) => mapController = c,
                        onCameraMove: _onCameraMove,
                        onCameraIdle: _onCameraIdle,
                      ),
                      const Center(
                        child: Icon(
                          Icons.location_pin,
                          size: 50,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),

                // ------------------- ADDRESS BOX -------------------
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.grey.shade200,
                  child: Text(
                    "$addressLine, $city, $stateName, $postalCode",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),

                _buildField("Door / Flat No.", doorCtrl),
                _buildField("Area", areaCtrl),
                _buildField("Landmark", landmarkCtrl),
              ],
            ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
