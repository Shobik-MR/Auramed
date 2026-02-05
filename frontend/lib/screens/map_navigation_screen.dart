import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/hospital.dart';
import '../services/api_service.dart';
import 'video_assistance_screen.dart';
import 'ai_guidance_screen.dart';

class MapNavigationScreen extends StatefulWidget {
  final double userLat;
  final double userLng;
  final Hospital hospital;
  final String emergencyType;

  const MapNavigationScreen({
    super.key,
    required this.userLat,
    required this.userLng,
    required this.hospital,
    required this.emergencyType,
  });

  @override
  State<MapNavigationScreen> createState() => _MapNavigationScreenState();
}

class _MapNavigationScreenState extends State<MapNavigationScreen> {
  final MapController mapController = MapController();
  List<LatLng> routePoints = [];
  bool isNavigating = false;
  String? preCheckinId;

  @override
  void initState() {
    super.initState();
    _generateRoute();
    _preCheckin();
  }

  void _generateRoute() {
    // Simple straight line route (in production, use routing service)
    setState(() {
      routePoints = [
        LatLng(widget.userLat, widget.userLng),
        LatLng(widget.hospital.lat, widget.hospital.lng),
      ];
    });
  }

  Future<void> _preCheckin() async {
    try {
      final id = await ApiService.preCheckin(
        widget.hospital.id,
        {
          'name': 'Emergency Patient',
          'age': 'Unknown',
          'contact': 'Emergency Contact',
        },
        widget.emergencyType,
        widget.hospital.eta ?? 15,
      );
      setState(() => preCheckinId = id);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pre-registration successful! Hospital has been notified.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pre-registration failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Navigate to ${widget.hospital.name}'),
        backgroundColor: const Color(0xFF1aa3a3),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.video_call),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VideoAssistanceScreen(
                    emergencyType: widget.emergencyType,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              center: LatLng(
                (widget.userLat + widget.hospital.lat) / 2,
                (widget.userLng + widget.hospital.lng) / 2,
              ),
              zoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.medocare.app',
              ),
              // Route polyline
              if (routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 4.0,
                      color: const Color(0xFF1aa3a3),
                    ),
                  ],
                ),
              // Markers
              MarkerLayer(
                markers: [
                  // User location
                  Marker(
                    point: LatLng(widget.userLat, widget.userLng),
                    builder: (context) => const Icon(
                      Icons.my_location,
                      color: Colors.blue,
                      size: 30,
                    ),
                  ),
                  // Hospital location
                  Marker(
                    point: LatLng(widget.hospital.lat, widget.hospital.lng),
                    builder: (context) => const Icon(
                      Icons.local_hospital,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Navigation Info Panel
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: widget.hospital.statusColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.local_hospital,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.hospital.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${widget.hospital.distance!.toStringAsFixed(1)} km • ETA: ${widget.hospital.eta} min',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatusChip(
                          'Beds Available',
                          '${widget.hospital.availableBeds}',
                          Colors.green,
                        ),
                        const SizedBox(width: 8),
                        if (preCheckinId != null)
                          _buildStatusChip(
                            'Pre-registered',
                            '✓',
                            Colors.blue,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Action Panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AIGuidanceScreen(
                                  emergencyType: widget.emergencyType,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.medical_services),
                          label: const Text('FIRST AID'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VideoAssistanceScreen(
                                  emergencyType: widget.emergencyType,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.video_call),
                          label: const Text('VIDEO HELP'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1aa3a3),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Call hospital
                      },
                      icon: const Icon(Icons.phone),
                      label: Text('CALL ${widget.hospital.name}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}