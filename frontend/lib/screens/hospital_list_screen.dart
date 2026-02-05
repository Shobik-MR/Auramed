import 'package:flutter/material.dart';
import '../models/hospital.dart';
import '../services/api_service.dart';
import 'map_navigation_screen.dart';
import 'ai_guidance_screen.dart';

class HospitalListScreen extends StatefulWidget {
  final double userLat;
  final double userLng;
  final String emergencyType;
  final String emergencySeverity;

  const HospitalListScreen({
    super.key,
    required this.userLat,
    required this.userLng,
    required this.emergencyType,
    required this.emergencySeverity,
  });

  @override
  State<HospitalListScreen> createState() => _HospitalListScreenState();
}

class _HospitalListScreenState extends State<HospitalListScreen> {
  List<Hospital> hospitals = [];
  List<Hospital> filteredHospitals = [];
  bool isLoading = true;
  String selectedFilter = 'all';
  Hospital? recommendedHospital;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    try {
      // Get nearby hospitals
      final nearbyHospitals = await ApiService.getNearbyHospitals(
        widget.userLat,
        widget.userLng,
      );

      // Get recommended hospital for emergency type
      final recommended = await ApiService.matchHospitalByEmergency(
        widget.userLat,
        widget.userLng,
        widget.emergencyType,
        widget.emergencySeverity,
      );

      setState(() {
        hospitals = nearbyHospitals;
        filteredHospitals = nearbyHospitals;
        recommendedHospital = recommended;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading hospitals: $e')),
      );
    }
  }

  void _filterHospitals(String filter) {
    setState(() {
      selectedFilter = filter;
      switch (filter) {
        case 'available':
          filteredHospitals = hospitals.where((h) => h.status == 'available').toList();
          break;
        case 'nearby':
          filteredHospitals = hospitals.where((h) => h.distance! <= 10).toList();
          break;
        case 'specialist':
          filteredHospitals = hospitals.where((h) => 
            h.specialists.any((s) => s.toLowerCase().contains(widget.emergencyType))
          ).toList();
          break;
        default:
          filteredHospitals = hospitals;
      }
    });
  }

  void _navigateToHospital(Hospital hospital) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapNavigationScreen(
          userLat: widget.userLat,
          userLng: widget.userLng,
          hospital: hospital,
          emergencyType: widget.emergencyType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.emergencyType.toUpperCase()} Emergency'),
        backgroundColor: const Color(0xFF1aa3a3),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.medical_services),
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
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Recommended Hospital Banner
                if (recommendedHospital != null)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade400, Colors.green.shade600],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.star, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'RECOMMENDED',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          recommendedHospital!.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${recommendedHospital!.distance!.toStringAsFixed(1)} km • ${recommendedHospital!.eta} min • ${recommendedHospital!.availableBeds} beds available',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => _navigateToHospital(recommendedHospital!),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.green,
                          ),
                          child: const Text('NAVIGATE NOW'),
                        ),
                      ],
                    ),
                  ),

                // Filter Chips
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildFilterChip('all', 'All Hospitals'),
                      _buildFilterChip('available', 'Available'),
                      _buildFilterChip('nearby', 'Nearby'),
                      _buildFilterChip('specialist', 'Specialist'),
                    ],
                  ),
                ),

                // Hospital List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredHospitals.length,
                    itemBuilder: (context, index) {
                      final hospital = filteredHospitals[index];
                      return _buildHospitalCard(hospital);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selectedFilter == value,
        onSelected: (_) => _filterHospitals(value),
        selectedColor: const Color(0xFF1aa3a3).withOpacity(0.2),
        checkmarkColor: const Color(0xFF1aa3a3),
      ),
    );
  }

  Widget _buildHospitalCard(Hospital hospital) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    hospital.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: hospital.statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    hospital.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hospital.address,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildInfoChip(
                  Icons.location_on,
                  '${hospital.distance!.toStringAsFixed(1)} km',
                  Colors.blue,
                ),
                const SizedBox(width: 8),
                _buildInfoChip(
                  Icons.access_time,
                  '${hospital.eta} min',
                  Colors.orange,
                ),
                const SizedBox(width: 8),
                _buildInfoChip(
                  Icons.bed,
                  '${hospital.availableBeds}/${hospital.emergencyBeds}',
                  hospital.statusColor,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 4,
              children: hospital.specialists.map((specialist) => Chip(
                label: Text(
                  specialist,
                  style: const TextStyle(fontSize: 12),
                ),
                backgroundColor: Colors.grey[200],
              )).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _navigateToHospital(hospital),
                    icon: const Icon(Icons.navigation),
                    label: const Text('NAVIGATE'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1aa3a3),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    // Call hospital
                  },
                  icon: const Icon(Icons.phone),
                  label: const Text('CALL'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}