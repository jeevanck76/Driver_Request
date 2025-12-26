import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:driver_request_user/core/constants/api_constants.dart';

class AuthService {
  
  // 🔧 DEV MODE: Set to true to bypass Twilio OTP for testing
  static const bool DEV_MODE = true;
  
  final String _accountSid = 'YOUR_TWILIO_ACCOUNT_SID';
  final String _authToken = 'YOUR_TWILIO_AUTH_TOKEN';
  final String _serviceSid = 'YOUR_TWILIO_SERVICE_SID';

  final String _baseUrl = ApiConstants.baseUrl;

  // Normalize phone number to E.164 format
  String _normalizePhoneNumber(String phoneNumber) {
    String cleaned = phoneNumber.replaceAll(RegExp(r'[\s\-\(\)]+'), '');
    if (cleaned.startsWith('+')) return cleaned;
    
    // If it's 10 digits, assume India (+91)
    if (cleaned.length == 10) return '+91$cleaned';
    
    // If it starts with 91 and is 12 digits, add +
    if (cleaned.length == 12 && cleaned.startsWith('91')) return '+$cleaned';
    
    // Otherwise just add + if missing
    return cleaned.startsWith('+') ? cleaned : '+$cleaned';
  }

  // Send OTP
  Future<bool> sendOtp(String phoneNumber) async {
    final normalizedPhone = _normalizePhoneNumber(phoneNumber);
    
    // DEV MODE: Skip Twilio and always return success
    if (DEV_MODE) {
      print('🔧 DEV MODE: Bypassing Twilio OTP for $normalizedPhone');
      print('   You can enter any code to proceed (e.g., 123456)');
      return true;
    }
    
    final url = Uri.parse(
        'https://verify.twilio.com/v2/Services/$_serviceSid/Verifications');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Basic ' + base64Encode(utf8.encode('$_accountSid:$_authToken')),
        },
        body: {
          'To': normalizedPhone,
          'Channel': 'sms',
        },
      );

      print('Twilio Send OTP Response: ${response.statusCode} - ${response.body}');
      return response.statusCode == 201;
    } catch (e) {
      print('Error sending OTP: $e');
      return false;
    }
  }

  // Verify OTP
  Future<bool> verifyOtp(String phoneNumber, String code) async {
    final normalizedPhone = _normalizePhoneNumber(phoneNumber);
    
    // DEV MODE: Accept any 6-digit code
    if (DEV_MODE) {
      print('🔧 DEV MODE: Bypassing Twilio verification for $normalizedPhone');
      print('   Code entered: $code (accepting any code)');
      // Accept any code that's 4-6 digits
      return code.length >= 4 && code.length <= 6;
    }
    
    final url = Uri.parse(
        'https://verify.twilio.com/v2/Services/$_serviceSid/VerificationCheck');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Basic ' + base64Encode(utf8.encode('$_accountSid:$_authToken')),
        },
        body: {
          'To': normalizedPhone,
          'Code': code,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'] == 'approved';
      }
      return false;
    } catch (e) {
      print('Error verifying OTP: $e');
      return false;
    }
  }

  // Check if user is already registered in the backend
  Future<bool> isUserRegistered(String phoneNumber) async {
    final normalizedPhone = _normalizePhoneNumber(phoneNumber);
    final encodedPhone = Uri.encodeComponent(normalizedPhone);
    final client = http.Client();
    try {
      // Add timestamp to prevent caching
      final uri = Uri.parse('$_baseUrl/users/$encodedPhone?t=${DateTime.now().millisecondsSinceEpoch}');
      print('Checking registration for: $uri');
      
      final response = await client.get(uri).timeout(const Duration(seconds: 15));
      print('Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (!data['exists']) return false;
        
        final user = data['user'];
        return user['isProfileComplete'] == true || 
               (user['name'] != null && user['name'].toString().isNotEmpty);
      }
      return false;
    } catch (e) {
      String detail = e.toString();
      if (detail.contains('SocketException')) detail = 'Network unreachable (Check if Phone & Laptop are on same Wi-Fi)';
      if (detail.contains('Timeout')) detail = 'Connection timed out (Server taking too long)';
      print('Network Error: $e');
      throw Exception('Server unreachable: $detail. IP: ${ApiConstants.serverIp}');
    } finally {
      client.close();
    }
  }

  // Get User Profile from backend
  Future<Map<String, dynamic>?> getUserProfile(String phoneNumber) async {
    final normalizedPhone = _normalizePhoneNumber(phoneNumber);
    final encodedPhone = Uri.encodeComponent(normalizedPhone);
    final client = http.Client();
    try {
      final uri = Uri.parse('$_baseUrl/users/$encodedPhone?t=${DateTime.now().millisecondsSinceEpoch}');
      final response = await client.get(uri).timeout(const Duration(seconds: 15));
          
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['exists']) {
          return data['user'];
        }
      }
      return null;
    } catch (e) {
      String detail = e.toString();
      if (detail.contains('SocketException')) detail = 'Network unreachable (Check if Phone & Laptop are on same Wi-Fi)';
      if (detail.contains('Timeout')) detail = 'Connection timed out (Server taking too long)';
      print('Network Error: $e');
      throw Exception('Connection failed: $detail. IP: ${ApiConstants.serverIp}');
    } finally {
      client.close();
    }
  }

  // Save User Profile to backend
  Future<bool> saveProfile({
    required String phoneNumber,
    required String name,
    required String email,
    required String dob,
  }) async {
    final normalizedPhone = _normalizePhoneNumber(phoneNumber);
    final client = http.Client();
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/users/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phoneNumber': normalizedPhone,
          'name': name,
          'email': email,
          'dob': dob,
        }),
      ).timeout(const Duration(seconds: 15));
      return response.statusCode == 200;
    } catch (e) {
      print('Network Error: $e');
      throw Exception('Failed to save profile. Server unreachable.');
    } finally {
      client.close();
    }
  }
}
