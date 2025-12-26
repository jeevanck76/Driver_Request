import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:driver_request_user/features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _isCheckingSession = true;
  String? _error;
  String? _phoneNumber;
  bool _registrationRequired = false;

  AuthProvider() {
    // DISABLED: Auto-login removed - app always starts at login screen
    // loadSession();
    _isCheckingSession = false; // Skip session check, go straight to login
  }

  bool get isLoading => _isLoading;
  bool get isCheckingSession => _isCheckingSession;
  String? get error => _error;
  String? get phoneNumber => _phoneNumber;
  bool get registrationRequired => _registrationRequired;

  Future<void> loadSession() async {
    _isCheckingSession = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _phoneNumber = prefs.getString('phone_number');
      if (_phoneNumber != null) {
        try {
          _registrationRequired = !(await _authService.isUserRegistered(_phoneNumber!));
        } catch (e) {
          print('Auto-login failed: $e');
          _phoneNumber = null; 
        }
      }
    } catch (e) {
      print('Error loading session: $e');
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> sendOtp(String phoneNumber) async {
    setLoading(true);
    _error = null;
    _phoneNumber = phoneNumber;
    final success = await _authService.sendOtp(phoneNumber);
    if (!success) {
      _error = "Failed to send OTP";
    }
    setLoading(false);
    return success;
  }

  Future<bool> verifyOtp(String otp) async {
    setLoading(true);
    _error = null;
    try {
      final success = await _authService.verifyOtp(_phoneNumber!, otp);
      if (success) {
        try {
          _registrationRequired = !(await _authService.isUserRegistered(_phoneNumber!));
        } catch (e) {
          _error = "Could not verify account: ${e.toString().replaceAll('Exception:', '')}";
          setLoading(false);
          return false;
        }
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('phone_number', _phoneNumber!);
      } else {
        _error = "Invalid OTP";
      }
      setLoading(false);
      return success;
    } catch (e) {
      _error = "Verification failed: ${e.toString().replaceAll('Exception:', '')}";
      setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('phone_number');
    _phoneNumber = null;
    _registrationRequired = false;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
