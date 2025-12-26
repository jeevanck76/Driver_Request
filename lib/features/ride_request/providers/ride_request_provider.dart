import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:driver_request_user/core/constants/api_constants.dart';
import 'package:driver_request_user/features/ride_request/models/ride_request_model.dart';

class RideRequestProvider extends ChangeNotifier {
  final String _baseUrl = ApiConstants.baseUrl;
  
  bool _isLoading = false;
  String? _error;
  List<RideRequest> _requests = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<RideRequest> get requests => _requests;

  Future<bool> createRequest({
    required String phoneNumber,
    required String pickup,
    required String destination,
    required String carType,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/requests'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phoneNumber': phoneNumber,
          'pickup': pickup,
          'destination': destination,
          'carType': carType,
          'notes': notes,
        }),
      );

      _isLoading = false;
      if (response.statusCode == 200) {
        fetchRequests(phoneNumber);
        return true;
      } else {
        _error = "Failed to create request: ${response.body}";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = "Network error: $e";
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchRequests(String phoneNumber) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final encodedPhone = Uri.encodeComponent(phoneNumber);
      final response = await http.get(Uri.parse('$_baseUrl/requests/$encodedPhone'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _requests = data.map((json) => RideRequest.fromJson(json)).toList();
      } else {
        _error = "Failed to load requests";
      }
    } catch (e) {
      _error = "Network error: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteRequest(int id) async {
    try {
      final response = await http.delete(Uri.parse('$_baseUrl/requests/$id'));
      
      if (response.statusCode == 200) {
        _requests.removeWhere((req) => req.id == id);
        notifyListeners();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Delete error: $e");
      return false;
    }
  }

  void clear() {
    _requests = [];
    _error = null;
    notifyListeners();
  }
}
