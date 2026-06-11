import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import 'write_review_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<dynamic> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  // ── Fetch from GET /api/bookings/my ─────────────────────────────────────────
  Future<void> _loadBookings() async {
    setState(() => _loading = true);
    try {
      final bookings = await BookingService.getMyBookings();
      setState(() => _bookings = bookings);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load bookings. Check your network.');
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── Cancel a booking via PUT /api/bookings/:id/cancel ───────────────────────
  Future<void> _cancelBooking(String bookingId) async {
    try {
      await BookingService.cancelBooking(bookingId);
      _snack('Booking cancelled');
      _loadBookings(); // refresh list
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
        return Colors.orange; // pending
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'MY BOOKINGS',
            onBack: () => Navigator.pop(context),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 32, 22, 38),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff6c3df4),
                  Color(0xff9b2ff3),
                  Color(0xffc238e7),
                ],
              ),
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Bookings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Track your hostel booking requests',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _bookings.isEmpty
                    ? const Center(child: Text('No bookings yet'))
                    : RefreshIndicator(
                        onRefresh: _loadBookings,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(18),
                          itemCount: _bookings.length,
                          itemBuilder: (context, index) {
                            final b =
                                Map<String, dynamic>.from(_bookings[index]);
                            final hostel = b['hostel'] as Map? ?? {};
                            final hostelName = hostel['name'] ?? 'Hostel';
                            final status = b['status'] ?? 'pending';
                            final checkIn = b['checkIn']
                                    ?.toString()
                                    .substring(0, 10) ??
                                '';
                            final checkOut = b['checkOut']
                                    ?.toString()
                                    .substring(0, 10) ??
                                '';
                            final totalPrice =
                                'Rs. ${b['totalPrice'] ?? 0}';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.07),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        height: 52,
                                        width: 52,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xff6c4df6),
                                              Color(0xffb238e8)
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: const Icon(
                                            Icons.book_online,
                                            color: Colors.white),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              hostelName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '$checkIn → $checkOut',
                                              style: const TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 13),
                                            ),
                                            Text(
                                              totalPrice,
                                              style: const TextStyle(
                                                  color: Color(0xff6c4df6),
                                                  fontWeight:
                                                      FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        _statusLabel(status),
                                        style: TextStyle(
                                          color: _statusColor(status),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Action buttons depending on status
                                  if (status == 'approved') ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      WriteReviewScreen(
                                                    hostelName: hostelName,
                                                    hostelId:
                                                        hostel['_id'] ?? '',
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(
                                                Icons.star_outline,
                                                size: 16),
                                            label:
                                                const Text('Review'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.orange,
                                              side: const BorderSide(
                                                  color: Colors.orange),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                  if (status == 'pending') ...[
                                    const SizedBox(height: 12),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () =>
                                            _cancelBooking(b['_id']),
                                        child: const Text(
                                          'Cancel Booking',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}