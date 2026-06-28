import 'api_service.dart';

class BookingService {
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

  static Future<List<dynamic>> getMyBookings() async {
    final data = await ApiService.get('/bookings/my');
    return data['bookings'] ?? [];
  }

  static Future<void> cancelBooking(String bookingId) async {
    await ApiService.put('/bookings/$bookingId/cancel', {});
  }

  static Future<List<dynamic>> getOwnerBookings() async {
    final data = await ApiService.get('/bookings/owner');
    return data['bookings'] ?? [];
  }

  static Future<Map<String, dynamic>> getOwnerStats() async {
    return ApiService.get('/bookings/owner-stats');
  }

  static Future<void> updateBookingStatus(
      String bookingId, String status) async {
    await ApiService.put('/bookings/$bookingId/status', {'status': status});
  }

  static Future<List<dynamic>> getAllBookings() async {
    final data = await ApiService.get('/bookings');
    return data['bookings'] ?? [];
  }

  static Future<Map<String, dynamic>> getBookingStats() async {
    return ApiService.get('/bookings/stats');
  }
}

class PaymentService {
  static Future<Map<String, dynamic>> initiatePayment(
      String bookingId) async {
    return ApiService.post('/payments/initiate', {'bookingId': bookingId});
  }

  static Future<Map<String, dynamic>> verifyPayment({
    required String pidx,
    required String bookingId,
  }) async {
    return ApiService.post(
        '/payments/verify', {'pidx': pidx, 'bookingId': bookingId});
  }

  static Future<Map<String, dynamic>> confirmCashPayment(
      String bookingId) async {
    return ApiService.post('/payments/cash', {'bookingId': bookingId});
  }
}

class ReviewService {
  static Future<List<dynamic>> getHostelReviews(String hostelId) async {
    final data = await ApiService.get('/reviews/hostel/$hostelId');
    return data['reviews'] ?? [];
  }

  /// Returns the current user's review for [hostelId], or null if they
  /// haven't reviewed it yet. Uses GET /api/reviews/my/:hostelId.
  static Future<Map<String, dynamic>?> getMyReview(String hostelId) async {
    final data = await ApiService.get('/reviews/my/$hostelId');
    final review = data['review'];
    if (review == null) return null;
    return Map<String, dynamic>.from(review as Map);
  }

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

  static Future<void> deleteReview(String reviewId) async {
    await ApiService.delete('/reviews/$reviewId');
  }
}

class UserService {
  static Future<Map<String, dynamic>> getProfile() async {
    final data = await ApiService.get('/users/profile');
    return data['user'];
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? phone,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (phone != null) body['phone'] = phone;
    final data = await ApiService.put('/users/profile', body);
    return data['user'];
  }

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

  static Future<List<dynamic>> getAllUsers() async {
    final data = await ApiService.get('/users');
    return data['users'] ?? [];
  }

  static Future<List<dynamic>> getKYCApplications({String? status}) async {
    final query = status != null ? '?status=$status' : '';
    final data = await ApiService.get('/users/kyc-applications$query');
    return data['applications'] ?? [];
  }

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

  static Future<List<dynamic>> getOwners() async {
    final data = await ApiService.get('/users/owners');
    return data['owners'] ?? [];
  }

  static Future<void> deleteOwner(String ownerId) async {
    await ApiService.delete('/users/owners/$ownerId');
  }
}

class NotificationService {
  static Future<List<dynamic>> getNotifications() async {
    final data = await ApiService.get('/notifications');
    return data['notifications'] ?? [];
  }

  static Future<int> getUnreadCount() async {
    final data = await ApiService.get('/notifications/unread-count');
    return (data['count'] ?? 0) as int;
  }

  static Future<void> markAsRead(String notificationId) async {
    await ApiService.put('/notifications/$notificationId/read', {});
  }

  static Future<void> markAllRead() async {
    await ApiService.put('/notifications/read-all', {});
  }

  static Future<void> deleteNotification(String notificationId) async {
    await ApiService.delete('/notifications/$notificationId');
  }
}

class ChatService {
  static Future<List<dynamic>> getConversations() async {
    final data = await ApiService.get('/chat/conversations');
    return data['conversations'] ?? [];
  }

  static Future<List<dynamic>> getMessages(String conversationId) async {
    final data = await ApiService.get(
        '/chat/conversations/$conversationId/messages');
    return data['messages'] ?? [];
  }

  static Future<Map<String, dynamic>> sendMessage(
    String conversationId,
    String text,
  ) async {
    final data = await ApiService.post(
      '/chat/conversations/$conversationId/messages',
      {'text': text}, 
    );
    return data['message'] ?? data;
  }

  static Future<int> getUnreadCount() async {
    final data = await ApiService.get('/chat/unread');
    return (data['unreadCount'] ?? 0) as int;
  }
}

class ContactService {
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