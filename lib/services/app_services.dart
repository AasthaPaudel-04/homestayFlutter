import 'dart:io';
import 'api_service.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// BOOKING SERVICE  —  /api/bookings
// ═══════════════════════════════════════════════════════════════════════════════
class BookingService {
  // ── POST /api/bookings  (user, protected) ────────────────────────────────────
  /// [checkIn] and [checkOut] must be ISO-8601 strings, e.g. "2025-07-01".
  /// The backend calculates totalPrice = hostel.price × days × guests.
  static Future<Map<String, dynamic>> createBooking({
    required String hostelId,
    required String checkIn,
    required String checkOut,
    int guests = 1,
    String specialRequests = '',
  }) async {
    final data = await ApiService.post('/bookings', {
      'hostelId': hostelId,
      'checkIn': checkIn,
      'checkOut': checkOut,
      'guests': guests,
      'specialRequests': specialRequests,
    });
    return data['booking'];
  }

  // ── GET /api/bookings/my  (user, protected) ──────────────────────────────────
  static Future<List<dynamic>> getMyBookings() async {
    final data = await ApiService.get('/bookings/my');
    return data['bookings'] ?? [];
  }

  // ── PUT /api/bookings/:id/cancel  (user, protected) ─────────────────────────
  static Future<void> cancelBooking(String bookingId) async {
    await ApiService.put('/bookings/$bookingId/cancel', {});
  }

  // ── GET /api/bookings/owner  (owner, protected) ──────────────────────────────
  static Future<List<dynamic>> getOwnerBookings() async {
    final data = await ApiService.get('/bookings/owner');
    return data['bookings'] ?? [];
  }

  // ── GET /api/bookings/owner-stats  (owner, protected) ────────────────────────
  static Future<Map<String, dynamic>> getOwnerStats() async {
    return ApiService.get('/bookings/owner-stats');
  }

  // ── PUT /api/bookings/:id/status  (owner or admin, protected) ────────────────
  /// [status] must be one of: 'approved' | 'rejected'
  static Future<void> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    await ApiService.put('/bookings/$bookingId/status', {'status': status});
  }

  // ── GET /api/bookings  (admin, protected) ────────────────────────────────────
  static Future<List<dynamic>> getAllBookings() async {
    final data = await ApiService.get('/bookings');
    return data['bookings'] ?? [];
  }

  // ── GET /api/bookings/stats  (admin, protected) ──────────────────────────────
  static Future<Map<String, dynamic>> getBookingStats() async {
    return ApiService.get('/bookings/stats');
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PAYMENT SERVICE  —  /api/payments  (Khalti)
// ═══════════════════════════════════════════════════════════════════════════════
class PaymentService {
  // ── POST /api/payments/initiate  (user, protected) ───────────────────────────
  /// Initiates a Khalti payment for an approved booking.
  /// Returns { payment_url, pidx } — open payment_url in a WebView or browser.
  static Future<Map<String, dynamic>> initiatePayment(String bookingId) async {
    return ApiService.post('/payments/initiate', {'bookingId': bookingId});
  }

  // ── POST /api/payments/verify  (user, protected) ────────────────────────────
  /// Verify the payment after Khalti redirects back.
  /// [pidx] is the payment token from Khalti's redirect URL.
  static Future<Map<String, dynamic>> verifyPayment({
    required String pidx,
    required String bookingId,
  }) async {
    return ApiService.post('/payments/verify', {
      'pidx': pidx,
      'bookingId': bookingId,
    });
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// REVIEW SERVICE  —  /api/reviews
// ═══════════════════════════════════════════════════════════════════════════════
class ReviewService {
  // ── GET /api/reviews/hostel/:hostelId  (public) ──────────────────────────────
  static Future<List<dynamic>> getHostelReviews(String hostelId) async {
    final data = await ApiService.get('/reviews/hostel/$hostelId');
    return data['reviews'] ?? [];
  }

  // ── POST /api/reviews  (user, protected) ─────────────────────────────────────
  /// [rating] must be 1–5.
  static Future<Map<String, dynamic>> createReview({
    required String hostelId,
    required int rating,
    required String comment,
  }) async {
    final data = await ApiService.post('/reviews', {
      'hostelId': hostelId,
      'rating': rating,
      'comment': comment,
    });
    return data['review'] ?? data;
  }

  // ── PUT /api/reviews/:id  (user, protected) ──────────────────────────────────
  static Future<Map<String, dynamic>> updateReview(
    String reviewId, {
    int? rating,
    String? comment,
  }) async {
    final body = <String, dynamic>{};
    if (rating != null) body['rating'] = rating;
    if (comment != null) body['comment'] = comment;
    final data = await ApiService.put('/reviews/$reviewId', body);
    return data['review'] ?? data;
  }

  // ── DELETE /api/reviews/:id  (user, protected) ───────────────────────────────
  static Future<void> deleteReview(String reviewId) async {
    await ApiService.delete('/reviews/$reviewId');
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// USER SERVICE  —  /api/users
// ═══════════════════════════════════════════════════════════════════════════════
class UserService {
  // ── GET /api/users/profile  (protected) ──────────────────────────────────────
  static Future<Map<String, dynamic>> getProfile() async {
    final data = await ApiService.get('/users/profile');
    return data['user'];
  }

  // ── PUT /api/users/profile  (protected) ──────────────────────────────────────
  /// Pass [profilePicture] to upload a new avatar.
  static Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? phone,
    String? businessName,
    String? businessAddress,
    File? profilePicture,
  }) async {
    final fields = <String, String>{};
    if (name != null) fields['name'] = name;
    if (phone != null) fields['phone'] = phone;
    if (businessName != null) fields['businessName'] = businessName;
    if (businessAddress != null) fields['businessAddress'] = businessAddress;

    Map<String, dynamic> data;
    if (profilePicture != null) {
      data = await ApiService.putMultipart(
        '/users/profile',
        fields: fields,
        files: {'profilePicture': profilePicture},
      );
    } else {
      data = await ApiService.put('/users/profile', fields.cast<String, dynamic>());
    }
    return data['user'];
  }

  // ── PUT /api/users/change-password  (protected) ──────────────────────────────
  static Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await ApiService.put('/users/change-password', {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    return data['message'] as String;
  }

  // ── Admin endpoints ──────────────────────────────────────────────────────────

  /// GET /api/users  (admin)
  static Future<List<dynamic>> getAllUsers() async {
    final data = await ApiService.get('/users');
    return data['users'] ?? [];
  }

  /// GET /api/users/kyc-applications  (admin)
  static Future<List<dynamic>> getKYCApplications() async {
    final data = await ApiService.get('/users/kyc-applications');
    return data['applications'] ?? data['users'] ?? [];
  }

  /// PUT /api/users/kyc/:id  (admin)
  /// [status] is 'approved' or 'rejected'; [rejectionReason] used when rejecting.
  static Future<void> reviewKYC(
    String userId,
    String status, {
    String rejectionReason = '',
  }) async {
    await ApiService.put('/users/kyc/$userId', {
      'status': status,
      if (rejectionReason.isNotEmpty) 'rejectionReason': rejectionReason,
    });
  }

  /// GET /api/users/owners  (admin)
  static Future<List<dynamic>> getOwners() async {
    final data = await ApiService.get('/users/owners');
    return data['owners'] ?? data['users'] ?? [];
  }

  /// DELETE /api/users/owners/:id  (admin)
  static Future<void> deleteOwner(String ownerId) async {
    await ApiService.delete('/users/owners/$ownerId');
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// NOTIFICATION SERVICE  —  /api/notifications
// ═══════════════════════════════════════════════════════════════════════════════
class NotificationService {
  // ── GET /api/notifications  (protected) ──────────────────────────────────────
  static Future<List<dynamic>> getNotifications() async {
    final data = await ApiService.get('/notifications');
    return data['notifications'] ?? [];
  }

  // ── GET /api/notifications/unread-count  (protected) ─────────────────────────
  static Future<int> getUnreadCount() async {
    final data = await ApiService.get('/notifications/unread-count');
    return (data['count'] ?? 0) as int;
  }

  // ── PUT /api/notifications/:id/read  (protected) ─────────────────────────────
  static Future<void> markAsRead(String notificationId) async {
    await ApiService.put('/notifications/$notificationId/read', {});
  }

  // ── PUT /api/notifications/read-all  (protected) ─────────────────────────────
  static Future<void> markAllRead() async {
    await ApiService.put('/notifications/read-all', {});
  }

  // ── DELETE /api/notifications/:id  (protected) ───────────────────────────────
  static Future<void> deleteNotification(String notificationId) async {
    await ApiService.delete('/notifications/$notificationId');
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// CHAT SERVICE  —  /api/chat  (REST calls; Socket.IO handled separately)
// ═══════════════════════════════════════════════════════════════════════════════
class ChatService {
  // ── GET /api/chat/conversations  (protected) ─────────────────────────────────
  static Future<List<dynamic>> getConversations() async {
    final data = await ApiService.get('/chat/conversations');
    return data['conversations'] ?? [];
  }

  // ── GET /api/chat/conversations/:id/messages  (protected) ────────────────────
  static Future<List<dynamic>> getMessages(String conversationId) async {
    final data =
        await ApiService.get('/chat/conversations/$conversationId/messages');
    return data['messages'] ?? [];
  }

  // ── POST /api/chat/conversations/:id/messages  (protected) ───────────────────
  static Future<Map<String, dynamic>> sendMessage(
    String conversationId,
    String content,
  ) async {
    final data = await ApiService.post(
      '/chat/conversations/$conversationId/messages',
      {'content': content},
    );
    return data['message'] ?? data;
  }

  // ── GET /api/chat/unread  (protected) ─────────────────────────────────────────
  static Future<int> getUnreadCount() async {
    final data = await ApiService.get('/chat/unread');
    return (data['count'] ?? 0) as int;
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// CONTACT SERVICE  —  /api/contact
// ═══════════════════════════════════════════════════════════════════════════════
class ContactService {
  /// Submit a support/contact request.
  static Future<String> sendContactRequest({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    final data = await ApiService.post('/contact', {
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
    });
    return data['message'] as String;
  }
}