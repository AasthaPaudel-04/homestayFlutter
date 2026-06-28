import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central HTTP client for all backend calls.
/// Replace [baseUrl] with your server IP/domain before running.
class ApiService {
  // ── Change this to your server address ──────────────────────────────────────
  static const String baseUrl = 'http://192.168.0.103:5000/api';
  // For Chrome on same computer:     'http://localhost:5000/api'
  // For Android emulator:            'http://10.0.2.2:5000/api'
  // For real device on Wi-Fi:        'http://192.168.x.x:5000/api'
  // For production:                  'https://your-domain.com/api'
  // ─────────────────────────────────────────────────────────────────────────────

  static const String _tokenKey = 'auth_token';

  // ── Token storage ────────────────────────────────────────────────────────────

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ── Header builder ───────────────────────────────────────────────────────────

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Generic request helpers ──────────────────────────────────────────────────

  static Future<Map<String, dynamic>> get(String path) async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final headers = await _authHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final headers = await _authHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> delete(String path) async {
    final headers = await _authHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  
  static MediaType _mediaTypeForFilename(String filename) {
    final ext = filename.toLowerCase().split('.').last;
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      case 'gif':
        return MediaType('image', 'gif');
      case 'pdf':
        return MediaType('application', 'pdf');
      default:
        // Unknown/missing extension — assume image since that's by far the
        // most common upload type in this app (hostel photos, profile
        // pictures, KYC document photos).
        return MediaType('image', 'jpeg');
    }
  }

  static String _basenameOf(File file) {
    final segments = file.uri.pathSegments;
    return segments.isNotEmpty ? segments.last : 'upload';
  }

  // ── File-based multipart (mobile/desktop only, uses dart:io File) ────────────

  static Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String>? fields,
    Map<String, File>? files,
    List<File>? multiFiles,
    String fileField = 'file',
  }) async {
    final token = await getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) request.fields.addAll(fields);

    if (files != null) {
      for (final entry in files.entries) {
        final filename = _basenameOf(entry.value);
        request.files.add(
          await http.MultipartFile.fromPath(
            entry.key,
            entry.value.path,
            filename: filename,
            contentType: _mediaTypeForFilename(filename),
          ),
        );
      }
    }

    if (multiFiles != null) {
      for (final file in multiFiles) {
        final filename = _basenameOf(file);
        request.files.add(
          await http.MultipartFile.fromPath(
            fileField,
            file.path,
            filename: filename,
            contentType: _mediaTypeForFilename(filename),
          ),
        );
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> putMultipart(
    String path, {
    Map<String, String>? fields,
    Map<String, File>? files,
  }) async {
    final token = await getToken();
    final request = http.MultipartRequest('PUT', Uri.parse('$baseUrl$path'));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) request.fields.addAll(fields);

    if (files != null) {
      for (final entry in files.entries) {
        final filename = _basenameOf(entry.value);
        request.files.add(
          await http.MultipartFile.fromPath(
            entry.key,
            entry.value.path,
            filename: filename,
            contentType: _mediaTypeForFilename(filename),
          ),
        );
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  // ── Bytes-based multipart (works on web + mobile) ────────────────────────────
  // Use these for any file upload in the Flutter app — they work everywhere.

  static Future<Map<String, dynamic>> postMultipartBytes({
    required String path,
    required Uint8List fileBytes,
    required String fileName,
    required String fileField,
    Map<String, String>? fields,
  }) async {
    final token = await getToken();
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) request.fields.addAll(fields);

    request.files.add(
      http.MultipartFile.fromBytes(
        fileField,
        fileBytes,
        filename: fileName,
        contentType: _mediaTypeForFilename(fileName),
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> putMultipartBytes({
    required String path,
    required Uint8List fileBytes,
    required String fileName,
    required String fileField,
    Map<String, String>? fields,
  }) async {
    final token = await getToken();
    final request = http.MultipartRequest('PUT', Uri.parse('$baseUrl$path'));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (fields != null) request.fields.addAll(fields);

    request.files.add(
      http.MultipartFile.fromBytes(
        fileField,
        fileBytes,
        filename: fileName,
        contentType: _mediaTypeForFilename(fileName),
      ),
    );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  // ── Response parser ──────────────────────────────────────────────────────────

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    final message =
        body['message'] ?? 'Request failed (${response.statusCode})';
    throw ApiException(message, response.statusCode);
  }

  /// Build a full URL for an image path returned by the server
  /// e.g. "/uploads/photo.jpg" → "http://192.168.0.105:5000/uploads/photo.jpg"
  static String imageUrl(String path) {
    if (path.startsWith('http')) return path;
    final root = baseUrl.replaceFirst('/api', '');
    return '$root$path';
  }
}

/// Thrown whenever the backend returns a non-2xx status.
class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}