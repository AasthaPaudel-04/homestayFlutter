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
  String _filter = 'all';
  // Track which cards are being updated (to show per-card loaders)
  final Set<String> _updating = {};

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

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
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(String bookingId, String status) async {
    setState(() => _updating.add(bookingId));
    try {
      await BookingService.updateBookingStatus(bookingId, status);
      _snack(status == 'approved' ? 'Booking approved ✓' : 'Booking rejected');
      _loadRequests();
    } on ApiException catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _updating.remove(bookingId));
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  List<dynamic> get _filtered {
    if (_filter == 'all') return _requests;
    return _requests.where((b) => b['status'] == _filter).toList();
  }

  Map<String, int> get _counts {
    final counts = <String, int>{'all': _requests.length};
    for (final b in _requests) {
      final s = b['status'] as String? ?? 'pending';
      counts[s] = (counts[s] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f7ff),
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
                22, MediaQuery.of(context).padding.top + 16, 22, 0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff6c3df4), Color(0xff9b2ff3), Color(0xffc238e7)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Booking Requests',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900)),
                          Text('Review and manage guest requests',
                              style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: _loadRequests,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // ── Summary pills ──────────────────────────────────────────
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _summaryPill('Pending', Icons.hourglass_empty, Colors.amber,
                          _counts['pending'] ?? 0),
                      const SizedBox(width: 8),
                      _summaryPill('Approved', Icons.check_circle_outline, Colors.green,
                          _counts['approved'] ?? 0),
                      const SizedBox(width: 8),
                      _summaryPill('Rejected', Icons.cancel_outlined, Colors.red,
                          _counts['rejected'] ?? 0),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ── Filter tabs ────────────────────────────────────────────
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
                          padding: const EdgeInsets.only(right: 8, bottom: 14),
                          child: ChoiceChip(
                            label: Text(f.$2),
                            selected: _filter == f.$1,
                            onSelected: (_) => setState(() => _filter = f.$1),
                            selectedColor: Colors.white,
                            backgroundColor: Colors.white.withValues(alpha: 0.15),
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

          // ── List ──────────────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? _emptyState()
                    : RefreshIndicator(
                        onRefresh: _loadRequests,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final b = Map<String, dynamic>.from(_filtered[index]);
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
    final user     = b['user'] as Map? ?? {};
    final hostel   = b['hostel'] as Map? ?? {};
    final status   = b['status'] as String? ?? 'pending';
    final checkIn  = b['checkIn']?.toString().substring(0, 10) ?? '';
    final checkOut = b['checkOut']?.toString().substring(0, 10) ?? '';
    final total    = b['totalPrice'] ?? 0;
    final rooms    = b['guests'] ?? 1;
    final note     = b['specialRequests'] as String? ?? '';
    final bookingId = b['_id'] as String? ?? '';
    final payStatus = b['paymentStatus'] as String? ?? 'pending';
    final isUpdating = _updating.contains(bookingId);

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: status == 'pending'
              ? Colors.amber.withValues(alpha: 0.4)
              : Colors.transparent,
          width: status == 'pending' ? 1.5 : 0,
        ),
      ),
      child: Column(
        children: [
          // ── Top: user + status ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            decoration: BoxDecoration(
              color: _statusBg(status),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              children: [
                // Avatar
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xff6c4df6), Color(0xffb238e8)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      (user['name'] as String? ?? 'U').isNotEmpty
                          ? (user['name'] as String)[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user['name'] ?? 'Unknown',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w900)),
                      Text(user['email'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.black45, fontSize: 12)),
                    ],
                  ),
                ),
                _statusBadge(status),
              ],
            ),
          ),

          // ── Details ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
            child: Column(
              children: [
                _detailRow(Icons.home_work_outlined, 'Hostel',
                    hostel['name'] ?? '', const Color(0xff6c4df6)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _detailRow(Icons.login_outlined, 'Check-in',
                          checkIn, Colors.teal),
                    ),
                    Expanded(
                      child: _detailRow(Icons.logout_outlined, 'Check-out',
                          checkOut, Colors.orange),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _detailRow(Icons.bed_outlined, 'Rooms',
                          '$rooms room${rooms != 1 ? 's' : ''}', Colors.indigo),
                    ),
                    Expanded(
                      child: _detailRow(Icons.money, 'Total',
                          'Rs. $total', Colors.green.shade700),
                    ),
                  ],
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.sticky_note_2_outlined,
                            size: 16, color: Colors.amber.shade700),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(note,
                              style: TextStyle(
                                  color: Colors.amber.shade900, fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                ],
                // Payment status
                if (status == 'approved') ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: payStatus == 'completed'
                          ? Colors.green.shade50
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          payStatus == 'completed'
                              ? Icons.check_circle
                              : Icons.payment_outlined,
                          size: 15,
                          color: payStatus == 'completed'
                              ? Colors.green.shade700
                              : Colors.blue.shade700,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          payStatus == 'completed'
                              ? 'Payment received'
                              : payStatus == 'initiated'
                                  ? 'Payment in progress'
                                  : 'Awaiting payment from guest',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: payStatus == 'completed'
                                ? Colors.green.shade700
                                : Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // ── Actions ────────────────────────────────────────────────────
          if (status == 'pending') ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
              child: isUpdating
                  ? const Center(
                      child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: CircularProgressIndicator(),
                    ))
                  : Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _updateStatus(bookingId, 'approved'),
                            icon: const Icon(Icons.check, size: 16),
                            label: const Text('Approve'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _updateStatus(bookingId, 'rejected'),
                            icon: const Icon(Icons.close, size: 16),
                            label: const Text('Reject'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ] else ...[
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.black38, fontSize: 10)),
              Text(value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryPill(
      String label, IconData icon, Color color, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text('$count $label',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12)),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final cfg = {
      'pending':   (Colors.amber,  Icons.hourglass_empty, 'Pending'),
      'approved':  (Colors.green,  Icons.check_circle,    'Approved'),
      'rejected':  (Colors.red,    Icons.cancel,          'Rejected'),
      'cancelled': (Colors.grey,   Icons.block,           'Cancelled'),
    };
    final c = cfg[status] ?? (Colors.grey, Icons.help_outline, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: (c.$1 as Color).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: (c.$1 as Color).withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(c.$2, color: c.$1 as Color, size: 13),
          const SizedBox(width: 4),
          Text(c.$3,
              style: TextStyle(
                  color: c.$1 as Color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'approved':  return Colors.green.shade50;
      case 'rejected':  return Colors.red.shade50;
      case 'cancelled': return Colors.grey.shade50;
      default:          return Colors.amber.shade50;
    }
  }

  Widget _emptyState() {
    final msgs = {
      'all':       ('No booking requests yet', 'When guests book your hostels, requests will appear here.'),
      'pending':   ('No pending requests', 'All requests have been reviewed.'),
      'approved':  ('No approved bookings', 'Approved booking requests will show here.'),
      'rejected':  ('No rejected requests', 'Rejected booking requests will show here.'),
      'cancelled': ('No cancelled bookings', 'Cancelled bookings will show here.'),
    };
    final m = msgs[_filter] ?? ('No requests', '');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: const Color(0xff6c4df6).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.book_online_outlined,
                  size: 44, color: Color(0xff6c4df6)),
            ),
            const SizedBox(height: 18),
            Text(m.$1,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(m.$2,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black45, height: 1.5)),
          ],
        ),
      ),
    );
  }
}