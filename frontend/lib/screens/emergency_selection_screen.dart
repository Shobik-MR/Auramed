import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'hospital_list_screen.dart';
import '../services/api_service.dart';

class EmergencySelectionScreen extends StatefulWidget {
  const EmergencySelectionScreen({super.key});

  @override
  State<EmergencySelectionScreen> createState() => _EmergencySelectionScreenState();
}

class _EmergencySelectionScreenState extends State<EmergencySelectionScreen> {
  Position? currentPosition;
  bool isLoadingLocation = false;

  final List<Map<String, dynamic>> emergencyTypes = [
    {
      'type': 'cardiac',
      'title': 'Heart Attack / Cardiac',
      'icon': Icons.favorite,
      'color': Colors.red,
      'severity': 'critical'
    },
    {
      'type': 'breathing',
      'title': 'Breathing Problems',
      'icon': Icons.air,
      'color': Colors.blue,
      'severity': 'critical'
    },
    {
      'type': 'trauma',
      'title': 'Accident / Trauma',
      'icon': Icons.local_hospital,
      'color': Colors.orange,
      'severity': 'high'
    },
    {
      'type': 'fracture',
      'title': 'Fracture / Broken Bone',
      'icon': Icons.healing,
      'color': Colors.purple,
      'severity': 'medium'
    },
    {
      'type': 'unconscious',
      'title': 'Unconscious Person',
      'icon': Icons.person_off,
      'color': Colors.red.shade700,
      'severity': 'critical'
    },
    {
      'type': 'bleeding',
      'title': 'Severe Bleeding',
      'icon': Icons.bloodtype,
      'color': Colors.red.shade800,
      'severity': 'high'
    },
    {
      'type': 'burns',
      'title': 'Burns',
      'icon': Icons.local_fire_department,
      'color': Colors.deepOrange,
      'severity': 'medium'
    },
    {
      'type': 'general',
      'title': 'General Emergency',
      'icon': Icons.emergency,
      'color': Colors.teal,
      'severity': 'medium'
    },
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => isLoadingLocation = true);
    
    try {
      final permission = await Permission.location.request();
      if (permission.isGranted) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        setState(() => currentPosition = position);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location error: $e')),
      );
    } finally {
      setState(() => isLoadingLocation = false);
    }
  }

  void _selectEmergency(Map<String, dynamic> emergency) async {
    if (currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Getting location...')),
      );
      await _getCurrentLocation();
      if (currentPosition == null) return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HospitalListScreen(
          userLat: currentPosition!.latitude,
          userLng: currentPosition!.longitude,
          emergencyType: emergency['type'],
          emergencySeverity: emergency['severity'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6ed26e),
      appBar: AppBar(
        title: const Text(
          'MedoCare Emergency',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1aa3a3),
        elevation: 2,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.local_hospital,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Select Emergency Type',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  currentPosition != null
                      ? 'Location: ${currentPosition!.latitude.toStringAsFixed(4)}, ${currentPosition!.longitude.toStringAsFixed(4)}'
                      : 'Getting location...',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: isLoadingLocation
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      padding: const EdgeInsets.all(20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.1,
                      ),
                      itemCount: emergencyTypes.length,
                      itemBuilder: (context, index) {
                        final emergency = emergencyTypes[index];
                        return Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: InkWell(
                            onTap: () => _selectEmergency(emergency),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    emergency['color'].withOpacity(0.1),
                                    emergency['color'].withOpacity(0.05),
                                  ],
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    emergency['icon'],
                                    size: 40,
                                    color: emergency['color'],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    emergency['title'],
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: emergency['color'],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: emergency['color'].withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      emergency['severity'].toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: emergency['color'],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Quick emergency call
          if (currentPosition != null) {
            final hospitals = await ApiService.getNearbyHospitals(
              currentPosition!.latitude,
              currentPosition!.longitude,
            );
            if (hospitals.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HospitalListScreen(
                    userLat: currentPosition!.latitude,
                    userLng: currentPosition!.longitude,
                    emergencyType: 'general',
                    emergencySeverity: 'critical',
                  ),
                ),
              );
            }
          }
        },
        backgroundColor: Colors.red,
        icon: const Icon(Icons.emergency, color: Colors.white),
        label: const Text(
          'EMERGENCY',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}