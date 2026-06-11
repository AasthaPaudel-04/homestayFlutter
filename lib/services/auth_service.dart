import 'dart:io';
import 'api_service.dart';

/// Covers every route in  /api/auth  and stores the JWT automatically.
class AuthService {
  // ── POST /api/auth/register ──────────────────────────────────────────────────
  /// Register a regular user.
  /// Returns the user map on success; throws [ApiException] on failure.
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final data = await ApiService.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
    });
    await ApiService.saveToken(data['token']);
    return data['user'];
  }

  // ── POST /api/auth/register-owner ────────────────────────────────────────────
  /// Register a hostel owner — requires a KYC document file.
  /// [kycDocument] is the local file chosen by the user.
  static Future<Map<String, dynamic>> registerOwner({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String businessName,
    required String businessAddress,
    required File kycDocument,
  }) async {
    final data = await ApiService.postMultipart(
      '/auth/register-owner',
      fields: {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'businessName': businessName,
        'businessAddress': businessAddress,
      },
      files: {'kycDocument': kycDocument},
    );
    await ApiService.saveToken(data['token']);
    return data['user'];
  }

  // ── POST /api/auth/login ─────────────────────────────────────────────────────
  /// Email + password login. Works for user / owner / admin — the role is
  /// returned inside the user object so the Flutter app can route accordingly.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await ApiService.post('/auth/login', {
      'email': email,
      'password': password,
    });
    await ApiService.saveToken(data['token']);
    return data['user'];
  }

  // ── POST /api/auth/google ────────────────────────────────────────────────────
  /// Google Sign-In using a pre-fetched Google user-info map.
  /// Obtain [googleUser] from the google_sign_in package, then pass
  /// the profile fields here.
  static Future<Map<String, dynamic>> googleAuth({
    required String sub,
    required String email,
    required String name,
    String? picture,
  }) async {
    final data = await ApiService.post('/auth/google', {
      'googleUser': {
        'sub': sub,
        'email': email,
        'name': name,
        'picture': picture ?? '',
      },
    });
    await ApiService.saveToken(data['token']);
    return data['user'];
  }

  // ── POST /api/auth/forgot-password ──────────────────────────────────────────
  /// Request a 6-digit OTP to the given email address.
  static Future<String> forgotPassword(String email) async {
    final data = await ApiService.post('/auth/forgot-password', {'email': email});
    return data['message'] as String;
  }

  // ── POST /api/auth/reset-password ───────────────────────────────────────────
  /// Submit the OTP received by email + the new password.
  static Future<String> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final data = await ApiService.post('/auth/reset-password', {
      'email': email,
      'otp': otp,
      'newPassword': newPassword,
    });
    return data['message'] as String;
  }

  // ── GET /api/auth/me ─────────────────────────────────────────────────────────
  /// Fetch the currently logged-in user's profile using the stored token.
  /// Useful for session restore on app start.
  static Future<Map<String, dynamic>> getMe() async {
    final data = await ApiService.get('/auth/me');
    return data['user'];
  }

  // ── Local logout ─────────────────────────────────────────────────────────────
  /// Clears the stored JWT. Call on logout button press.
  static Future<void> logout() async {
    await ApiService.clearToken();
  }

  /// Returns true if a token is stored (user may still be logged in).
  static Future<bool> isLoggedIn() async {
    final token = await ApiService.getToken();
    return token != null;
  }
}