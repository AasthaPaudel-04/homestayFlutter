import 'dart:io';
import 'api_service.dart';

/// Covers every route in  /api/hostels
class HostelService {
  // ── GET /api/hostels ─────────────────────────────────────────────────────────
  /// Fetch paginated hostel list.  All filter params are optional.
  ///
  /// Returns:
  ///   {
  ///     hostels: List,
  ///     total: int,
  ///     totalPages: int,
  ///     currentPage: int,
  ///   }
  static Future<Map<String, dynamic>> getHostels({
    String? search,
    String? city,
    double? minPrice,
    double? maxPrice,
    String? genderType,    // 'male' | 'female' | 'co-ed'
    List<String>? amenities,
    bool? availableOnly,
    int page = 1,
    int limit = 12,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (city != null && city.isNotEmpty) params['city'] = city;
    if (minPrice != null) params['minPrice'] = minPrice.toString();
    if (maxPrice != null) params['maxPrice'] = maxPrice.toString();
    if (genderType != null) params['genderType'] = genderType;
    if (amenities != null && amenities.isNotEmpty) {
      params['amenities'] = amenities.join(',');
    }
    if (availableOnly == true) params['availability'] = 'available';

    final query = Uri(queryParameters: params).query;
    return ApiService.get('/hostels?$query');
  }

  // ── GET /api/hostels/featured ────────────────────────────────────────────────
  /// Fetch hostels marked as featured (used on dashboard/home screens).
  static Future<List<dynamic>> getFeaturedHostels() async {
    final data = await ApiService.get('/hostels/featured');
    return data['hostels'] ?? data['data'] ?? [];
  }

  // ── GET /api/hostels/:id ─────────────────────────────────────────────────────
  /// Fetch full detail for a single hostel (includes owner info).
  static Future<Map<String, dynamic>> getHostel(String id) async {
    final data = await ApiService.get('/hostels/$id');
    return data['hostel'];
  }

  // ── GET /api/hostels/my-hostels  (owner, protected) ─────────────────────────
  /// Fetch hostels that belong to the currently authenticated owner.
  static Future<List<dynamic>> getMyHostels() async {
    final data = await ApiService.get('/hostels/my-hostels');
    return data['hostels'] ?? [];
  }

  // ── POST /api/hostels  (owner or admin, protected) ──────────────────────────
  /// Create a new hostel. [images] are local image files selected by the user.
  static Future<Map<String, dynamic>> createHostel({
    required String name,
    required String description,
    required String address,
    required String city,
    String state = '',
    required double price,
    required String genderType,
    required int totalRooms,
    required int availableRooms,
    List<String> amenities = const [],
    List<File> images = const [],
  }) async {
    final fields = <String, String>{
      'name': name,
      'description': description,
      'location[address]': address,
      'location[city]': city,
      'location[state]': state,
      'price': price.toString(),
      'genderType': genderType,
      'totalRooms': totalRooms.toString(),
      'availableRooms': availableRooms.toString(),
    };
    for (var i = 0; i < amenities.length; i++) {
      fields['amenities[$i]'] = amenities[i];
    }

    final fileMap = <String, File>{};
    for (var i = 0; i < images.length; i++) {
      fileMap['images'] = images[i]; // multer uses .array('images', 5)
    }

    // Use multipart for image uploads
    return ApiService.postMultipart('/hostels', fields: fields, files: fileMap);
  }

  // ── PUT /api/hostels/:id  (owner or admin, protected) ───────────────────────
  /// Update an existing hostel. Only pass fields that need updating.
  static Future<Map<String, dynamic>> updateHostel(
    String id, {
    String? name,
    String? description,
    String? address,
    String? city,
    String? state,
    double? price,
    String? genderType,
    int? totalRooms,
    int? availableRooms,
    List<String>? amenities,
    List<File>? newImages,
  }) async {
    final fields = <String, String>{};
    if (name != null) fields['name'] = name;
    if (description != null) fields['description'] = description;
    if (address != null) fields['location[address]'] = address;
    if (city != null) fields['location[city]'] = city;
    if (state != null) fields['location[state]'] = state;
    if (price != null) fields['price'] = price.toString();
    if (genderType != null) fields['genderType'] = genderType;
    if (totalRooms != null) fields['totalRooms'] = totalRooms.toString();
    if (availableRooms != null) {
      fields['availableRooms'] = availableRooms.toString();
    }
    if (amenities != null) {
      for (var i = 0; i < amenities.length; i++) {
        fields['amenities[$i]'] = amenities[i];
      }
    }

    if (newImages != null && newImages.isNotEmpty) {
      final fileMap = <String, File>{};
      for (final img in newImages) {
        fileMap['images'] = img;
      }
      return ApiService.putMultipart('/hostels/$id',
          fields: fields, files: fileMap);
    }

    return ApiService.put('/hostels/$id', fields.cast<String, dynamic>());
  }

  // ── DELETE /api/hostels/:id  (owner or admin, protected) ────────────────────
  static Future<void> deleteHostel(String id) async {
    await ApiService.delete('/hostels/$id');
  }

  // ── PUT /api/hostels/:id/verify  (admin only, protected) ────────────────────
  static Future<void> verifyHostel(String id) async {
    await ApiService.put('/hostels/$id/verify', {});
  }
}