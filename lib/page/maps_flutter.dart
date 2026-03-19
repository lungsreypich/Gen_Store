import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  // Initial position (e.g., Phnom Penh Center)
  LatLng _currentPosition = const LatLng(11.5564, 104.9282);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Location")),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition,
              zoom: 15,
            ),
            onCameraMove: (position) {
              _currentPosition = position.target;
            },
          ),
          // Center Pin Overlay
          const Center(
            child: Icon(Icons.location_on, size: 50, color: Colors.red),
          ),
          // Confirm Button
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E676),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: () {
                // Return the "caught" coordinates or a dummy address string
                String pickedAddress =
                    "Lat: ${_currentPosition.latitude.toStringAsFixed(4)}, Long: ${_currentPosition.longitude.toStringAsFixed(4)}";
                Navigator.pop(context, pickedAddress);
              },
              child: const Text(
                "Confirm Location",
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
