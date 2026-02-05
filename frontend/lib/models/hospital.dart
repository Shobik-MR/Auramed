class Hospital {
  final int id;
  final String name;
  final double lat;
  final double lng;
  final String address;
  final String phone;
  final int emergencyBeds;
  final int availableBeds;
  final List<String> specialists;
  final String status;
  final double? distance;
  final int? eta;

  Hospital({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.address,
    required this.phone,
    required this.emergencyBeds,
    required this.availableBeds,
    required this.specialists,
    required this.status,
    this.distance,
    this.eta,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      id: json['id'],
      name: json['name'],
      lat: json['lat'].toDouble(),
      lng: json['lng'].toDouble(),
      address: json['address'],
      phone: json['phone'],
      emergencyBeds: json['emergencyBeds'],
      availableBeds: json['availableBeds'],
      specialists: List<String>.from(json['specialists']),
      status: json['status'],
      distance: json['distance']?.toDouble(),
      eta: json['eta'],
    );
  }

  Color get statusColor {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'busy':
        return Colors.orange;
      case 'full':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}