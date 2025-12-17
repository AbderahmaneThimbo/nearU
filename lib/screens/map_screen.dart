import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final List<Marker> _markers = [];

  // Exemple de position initiale (ex : Nouakchott)
  static const LatLng _initialPosition = LatLng(18.0735, -15.9582);

  @override
  void initState() {
    super.initState();
    // Exemple : marker utilisateur connecté
    _markers.add(
      Marker(
        width: 50,
        height: 50,
        point: _initialPosition,
        child: const Icon(
          Icons.person_pin_circle,
          color: Colors.red,
          size: 40,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Carte')),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: _initialPosition,
          initialZoom: 15.0,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: const ['a', 'b', 'c'],
            userAgentPackageName: 'com.example.near_u',
          ),
          MarkerLayer(markers: _markers),
        ],
      ),
    );
  }
}
