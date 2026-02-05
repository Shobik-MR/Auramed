import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hospital.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000';

  static Future<List<Hospital>> getNearbyHospitals(double lat, double lng) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/hospitals/nearby?lat=$lat&lng=$lng'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> hospitalsJson = data['hospitals'];
        return hospitalsJson.map((json) => Hospital.fromJson(json)).toList();
      }
      throw Exception('Failed to load hospitals');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Hospital?> matchHospitalByEmergency(
    double lat,
    double lng,
    String emergencyType,
    String severity,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/match-hospital-by-emergency'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'lat': lat,
          'lng': lng,
          'emergencyType': emergencyType,
          'severity': severity,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['recommendedHospital'] != null) {
          return Hospital.fromJson(data['recommendedHospital']);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, dynamic>> getETA(int hospitalId, double lat, double lng) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/eta?hospitalId=$hospitalId&lat=$lat&lng=$lng'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to get ETA');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<String> preCheckin(
    int hospitalId,
    Map<String, dynamic> patientInfo,
    String emergencyType,
    int eta,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/precheckin'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'hospitalId': hospitalId,
          'patientInfo': patientInfo,
          'emergencyType': emergencyType,
          'eta': eta,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['preCheckinId'];
      }
      throw Exception('Pre-checkin failed');
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}