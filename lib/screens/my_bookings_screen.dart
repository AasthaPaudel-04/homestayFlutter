import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import 'write_review_screen.dart';
import 'payment_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<dynamic> _bookings = [];
  bool _loading = true;
  String _filter = 'all'; // all | pending | approved | rejected | cancelled

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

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

  Future<void> _cancelBooking(String bookingId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Cancel Booking'),
        content: const Text(
            'Are you sure you want to cancel this booking request?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes, Cancel',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await BookingService.cancelBooking(bookingId);
      _snack('Booking cancelled');
      _loadBookings();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // Returns true if this booking needs payment action
  bool _needsPayment(Map booking) {
    final status = booking['status'] ?? '';
    final paymentStatus = booking['paymentStatus'] ?? 'pending';
    // Show Pay button only when: owner approved AND not yet paid
    return status == 'approved' &&
        paymentStatus != 'completed' &&
        paymentStatus != 'initiated';
  }

  bool _paymentInitiated(Map booking) {
    return booking['status'] == 'approved' &&
        booking['paymentStatus'] == 'initiated';
  }

  bool _paymentDone(Map booking) {
    return booking['paymentStatus'] == 'completed';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':  return Colors.green;
      case 'rejected':  return Colors.red;
      case 'cancelled': return Colors.grey;
      default:          return Colors.orange;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'approved':  return Icons.check_circle_outline;
      case 'rejected':  return Icons.cancel_outlined;
      case 'cancelled': return Icons.block_outlined;
      default:          return Icons.hourglass_empty;
    }
  }

  List<dynamic> get _filtered {
    if (_filter == 'all') return _bookings;
    return _bookings.where((b) => b['status'] == _filter).toList();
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
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff6c3df4),
                  Color(0xff9b2ff3),
                  Color(0xffc238e7),
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Bookings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_bookings.length} booking${_bookings.length == 1 ? '' : 's'}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                // Status filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in [
                        ('all', 'All'),
                        ('pending', 'Pending'),
                        ('approved', 'Approved'),
                        ('rejected', 'Rejected'),
                        ('cancelled', 'Cancelled'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f.$2),
                            selected: _filter == f.$1,
                            onSelected: (_) =>
                                setState(() => _filter = f.$1),
                            selectedColor: Colors.white,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.15),
                            labelStyle: TextStyle(
                              color: _filter == f.$1
                                  ? const Color(0xff6c3df4)
                                  : Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: _filter == f.$1
                                    ? Colors.transparent
                                    : Colors.white30,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? _emptyState()
                    : RefreshIndicator(
                        onRefresh: _loadBookings,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(18),
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final b = Map<String, dynamic>.from(
                                _filtered[index]);
                            return _bookingCard(b);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _bookingCard(Map<String, dynamic> b) {
    final hostel = b['hostel'] as Map? ?? {};
    final hostelName = hostel['name'] ?? 'Hostel';
    final hostelId = hostel['_id'] ?? '';
    final status = b['status'] ?? 'pending';
    final checkIn =
        b['checkIn']?.toString().substring(0, 10) ?? '';
    final checkOut =
        b['checkOut']?.toString().substring(0, 10) ?? '';
    final totalPrice = b['totalPrice'] ?? 0;
    final bookingId = b['_id'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Top: hostel info + status ───────────────────────────
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xff6c4df6), Color(0xffb238e8)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child:
                      const Icon(Icons.book_online, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hostelName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 12, color: Colors.black45),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '$checkIn → $checkOut',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.black54, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Rs. $totalPrice',
                        style: const TextStyle(
                            color: Color(0xff6c4df6),
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: _statusColor(status).withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_statusIcon(status),
                          color: _statusColor(status), size: 13),
                      const SizedBox(width: 4),
                      Text(
                        status[0].toUpperCase() + status.substring(1),
                        style: TextStyle(
                          color: _statusColor(status),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Payment status strip ──────────────────────────────────
          if (status == 'approved') ...[
            Container(
              margin: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _paymentDone(b)
                    ? Colors.green.shade50
                    : _paymentInitiated(b)
                        ? Colors.blue.shade50
                        : Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _paymentDone(b)
                      ? Colors.green.shade200
                      : _paymentInitiated(b)
                          ? Colors.blue.shade200
                          : Colors.amber.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _paymentDone(b)
                        ? Icons.check_circle
                        : _paymentInitiated(b)
                            ? Icons.hourglass_top
                            : Icons.payment_outlined,
                    size: 16,
                    color: _paymentDone(b)
                        ? Colors.green.shade700
                        : _paymentInitiated(b)
                            ? Colors.blue.shade700
                            : Colors.amber.shade700,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _paymentDone(b)
                        ? 'Payment completed'
                        : _paymentInitiated(b)
                            ? 'Payment pending verification'
                            : 'Payment required to confirm stay',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _paymentDone(b)
                          ? Colors.green.shade700
                          : _paymentInitiated(b)
                              ? Colors.blue.shade700
                              : Colors.amber.shade800,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ── Pending: approval notice ──────────────────────────────
          if (status == 'pending') ...[
            Container(
              margin: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Waiting for owner approval — usually within 24 hours',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ── Action buttons ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Row(
              children: [
                // Cancel — only for pending bookings
                if (status == 'pending') ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _cancelBooking(bookingId),
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],

                // Pay — only for approved + unpaid
                if (_needsPayment(b)) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PaymentScreen(
                              hostelName: hostelName,
                              amount: 'Rs. $totalPrice',
                              duration:
                                  '$checkIn → $checkOut',
                              bookingId: bookingId,
                            ),
                          ),
                        ).then((_) => _loadBookings());
                      },
                      icon: const Icon(Icons.payment, size: 16),
                      label: const Text('Pay Now'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff6c3df4),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],

                // Review — only for approved (paid or not)
                if (status == 'approved') ...[
                  if (_needsPayment(b)) const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WriteReviewScreen(
                              hostelName: hostelName,
                              hostelId: hostelId,
                            ),
                          ),
                        );
                      },
                      icon:
                          const Icon(Icons.star_outline, size: 16),
                      label: const Text('Review'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                        padding:
                            const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final messages = {
      'all': 'No bookings yet',
      'pending': 'No pending requests',
      'approved': 'No approved bookings',
      'rejected': 'No rejected bookings',
      'cancelled': 'No cancelled bookings',
    };
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.book_online_outlined,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(
            messages[_filter] ?? 'No bookings',
            style: const TextStyle(
                color: Colors.black38,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}