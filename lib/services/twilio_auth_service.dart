import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TwilioAuthService {
  static const String _phoneKey = 'phone_number';
  static const String _isPhoneLoggedInKey = 'is_phone_logged_in';

  static String? get _accountSid => dotenv.env['TWILIO_ACCOUNT_SID'];
  static String? get _authToken => dotenv.env['TWILIO_AUTH_TOKEN'];
  static String? get _apiKey => dotenv.env['TWILIO_API_KEY'];
  static String? get _apiSecret => dotenv.env['TWILIO_API_SECRET'];
  static String? get _verifyServiceSid => dotenv.env['TWILIO_VERIFY_SERVICE_SID'];

  /// Generate HTTP Basic Authentication header from .env credentials
  static String? _getAuthHeader() {
    final accountSid = _accountSid?.trim() ?? '';
    final authToken = _authToken?.trim() ?? '';
    final apiKey = _apiKey?.trim() ?? '';
    final apiSecret = _apiSecret?.trim() ?? '';

    // Prefer Primary Auth Token if available
    if (accountSid.isNotEmpty && authToken.isNotEmpty) {
      final credentials = '$accountSid:$authToken';
      return 'Basic ${base64Encode(utf8.encode(credentials))}';
    }

    // Fallback to API Key + API Secret
    if (apiKey.isNotEmpty && apiSecret.isNotEmpty) {
      final credentials = '$apiKey:$apiSecret';
      return 'Basic ${base64Encode(utf8.encode(credentials))}';
    }

    return null;
  }

  /// Send OTP to the given phone number via Twilio Verify REST API
  /// Phone number must be in E.164 format (e.g., +919876543210)
  static Future<Map<String, dynamic>> sendOtp(String phoneNumber) async {
    final serviceSid = _verifyServiceSid?.trim() ?? '';
    if (serviceSid.isEmpty) {
      return {
        'success': false,
        'message':
            'TWILIO_VERIFY_SERVICE_SID is missing. Please set it in your .env file.',
      };
    }

    final authHeader = _getAuthHeader();
    if (authHeader == null) {
      return {
        'success': false,
        'message':
            'Twilio credentials missing. Please set TWILIO_AUTH_TOKEN (or API Key/Secret) in .env.',
      };
    }

    try {
      final uri = Uri.parse(
        'https://verify.twilio.com/v2/Services/$serviceSid/Verifications',
      );

      final response = await http.post(
        uri,
        headers: {
          'Authorization': authHeader,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'To': phoneNumber,
          'Channel': 'sms',
        },
      );

      final data = jsonDecode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          (data['status'] == 'pending' || data['status'] == 'approved')) {
        return {'success': true, 'message': 'OTP sent successfully!'};
      } else {
        final errorMsg = data['message'] ??
            'Failed to send OTP (Status: ${response.statusCode}).';
        return {
          'success': false,
          'message': errorMsg,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  /// Verify the OTP code entered by the user via Twilio Verify REST API
  static Future<Map<String, dynamic>> verifyOtp(
    String phoneNumber,
    String code,
  ) async {
    final serviceSid = _verifyServiceSid?.trim() ?? '';
    if (serviceSid.isEmpty) {
      return {
        'success': false,
        'message':
            'TWILIO_VERIFY_SERVICE_SID is missing. Please set it in your .env file.',
      };
    }

    final authHeader = _getAuthHeader();
    if (authHeader == null) {
      return {
        'success': false,
        'message': 'Twilio credentials missing in .env file.',
      };
    }

    try {
      final uri = Uri.parse(
        'https://verify.twilio.com/v2/Services/$serviceSid/VerificationCheck',
      );

      final response = await http.post(
        uri,
        headers: {
          'Authorization': authHeader,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'To': phoneNumber,
          'Code': code,
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'approved') {
        // Save phone session locally in SharedPreferences
        await _savePhoneSession(phoneNumber);
        return {'success': true, 'message': 'Phone verified successfully!'};
      } else if (data['status'] == 'pending') {
        return {
          'success': false,
          'message': 'Invalid OTP code. Please check and try again.',
        };
      } else {
        final errorMsg =
            data['message'] ?? 'Verification failed. Please try again.';
        return {
          'success': false,
          'message': errorMsg,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }

  /// Save phone session to SharedPreferences
  static Future<void> _savePhoneSession(String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isPhoneLoggedInKey, true);
    await prefs.setString(_phoneKey, phoneNumber);
  }

  /// Check if a phone user is logged in
  static Future<bool> isPhoneLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isPhoneLoggedInKey) ?? false;
  }

  /// Get the saved phone number
  static Future<String?> getPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneKey);
  }

  /// Clear phone session (logout)
  static Future<void> phoneLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isPhoneLoggedInKey);
    await prefs.remove(_phoneKey);
  }
}
