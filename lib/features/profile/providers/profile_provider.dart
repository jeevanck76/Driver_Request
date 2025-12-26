import 'package:driver_request_user/features/auth/services/auth_service.dart';
import 'package:flutter/material.dart';

class ProfileProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _userData;

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get userData => _userData;

  Future<bool> saveProfile({
    required String phoneNumber,
    required String name,
    required String email,
    required String dob,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _authService.saveProfile(
        phoneNumber: phoneNumber,
        name: name,
        email: email,
        dob: dob,
      );
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = e.toString().contains('Exception:') 
          ? e.toString().replaceAll('Exception: ', '') 
          : "Failed to save profile";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchProfile(String phoneNumber) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.getUserProfile(phoneNumber);
      if (response != null) {
        _userData = response;
      } else {
        _error = "User profile not found in database.";
      }
    } catch (e) {
      _error = e.toString().contains('Exception:') 
          ? e.toString().replaceAll('Exception: ', '') 
          : "Failed to fetch profile";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _userData = null;
    _error = null;
    notifyListeners();
  }
}
