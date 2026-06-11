import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';

class OwnerBookingRequestsScreen extends StatefulWidget {
  const OwnerBookingRequestsScreen({super.key});

  @override
  State<OwnerBookingRequestsScreen> createState() =>
      _OwnerBookingRequestsScreenState();
}

class _OwnerBookingRequestsScreenState
    extends State<OwnerBookingRequestsScreen> {
  List<dynamic> _requests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  // ── Fetch from GET /api/bookings/owner ──────────────────────────────────────
  Future<void> _loadRequests() async {
    setState(() => _loading = true);
    try {
      final list = await BookingService.getOwnerBookings();
      setState(() => _requests = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load booking requests.');
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── Approve / Reject via PUT /api/bookings/:id/status ───────────────────────
  Future<void> _updateStatus(String bookingId, String status) async {
    try {
      await BookingService.updateBookingStatus(bookingId, status);
      _snack('Booking ${status == 'approved' ? 'accepted' : 'rejected'}');
      _loadRequests(); // refresh
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Requests'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _requests.isEmpty
              ? const Center(child: Text('No booking requests yet'))
              : RefreshIndicator(
                  onRefresh: _loadRequests,
                  child: ListView.builder(
                    itemCount: _requests.length,
                    itemBuilder: (context, index) {
                      final b =
                          Map<String, dynamic>.from(_requests[index]);
                      final user = b['user'] as Map? ?? {};
                      final hostel = b['hostel'] as Map? ?? {};
                      final status = b['status'] ?? 'pending';
                      final checkIn =
                          b['checkIn']?.toString().substring(0, 10) ?? '';
                      final checkOut =
                          b['checkOut']?.toString().substring(0, 10) ?? '';

                      return Card(
                        margin: const EdgeInsets.all(12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Student name
                              Text(
                                user['name'] ?? 'Unknown',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text('Hostel: ${hostel['name'] ?? ''}'),
                              Text('Check-in: $checkIn'),
                              Text('Check-out: $checkOut'),
                              Text(
                                  'Total: Rs. ${b['totalPrice'] ?? 0}'),
                              Row(
                                children: [
                                  const Text('Status: '),
                                  Text(
                                    status.toUpperCase(),
                                    style: TextStyle(
                                      color: _statusColor(status),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              if (b['specialRequests'] != null &&
                                  (b['specialRequests'] as String)
                                      .isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Note: ${b['specialRequests']}',
                                  style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13),
                                ),
                              ],

                              // Only show Accept/Reject for pending bookings
                              if (status == 'pending') ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    ElevatedButton(
                                      onPressed: () => _updateStatus(
                                          b['_id'], 'approved'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text('Accept'),
                                    ),
                                    const SizedBox(width: 10),
                                    OutlinedButton(
                                      onPressed: () => _updateStatus(
                                          b['_id'], 'rejected'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side: const BorderSide(
                                            color: Colors.red),
                                      ),
                                      child: const Text('Reject'),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}