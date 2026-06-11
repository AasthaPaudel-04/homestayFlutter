import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';

class BookingFormScreen extends StatefulWidget {
  // Now receives the full hostel map so we can pass hostelId to the API
  final Map<String, dynamic> hostel;

  const BookingFormScreen({
    super.key,
    required this.hostel,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _checkInCtrl = TextEditingController();
  final _checkOutCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _checkInCtrl.dispose();
    _checkOutCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  // ── Pick a date and fill the text field ─────────────────────────────────────
  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      // Format as YYYY-MM-DD which the backend expects
      ctrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  // ── Submit booking to POST /api/bookings ─────────────────────────────────────
  Future<void> _submitBooking() async {
    if (_checkInCtrl.text.isEmpty || _checkOutCtrl.text.isEmpty) {
      _showError('Please select check-in and check-out dates');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await BookingService.createBooking(
        hostelId: widget.hostel['_id'],
        checkIn: _checkInCtrl.text,
        checkOut: _checkOutCtrl.text,
        specialRequests: _messageCtrl.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking request submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Could not connect to server. Check your network.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hostelName = widget.hostel['name'] ?? 'Hostel';

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBrandHeader(
              showBack: true,
              title: 'BOOKING',
              onBack: () => Navigator.pop(context),
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 34, 22, 42),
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
              child: Column(
                children: [
                  const Icon(Icons.book_online, color: Colors.white, size: 54),
                  const SizedBox(height: 14),
                  Text(
                    hostelName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Submit your booking request',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            Container(
              margin: const EdgeInsets.all(22),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Check-in — tapping opens date picker
                  GestureDetector(
                    onTap: () => _pickDate(_checkInCtrl),
                    child: AbsorbPointer(
                      child: ModernTextField(
                        label: 'Check-in Date',
                        icon: Icons.calendar_month,
                        controller: _checkInCtrl,
                        hintText: 'Tap to select',
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Check-out
                  GestureDetector(
                    onTap: () => _pickDate(_checkOutCtrl),
                    child: AbsorbPointer(
                      child: ModernTextField(
                        label: 'Check-out Date',
                        icon: Icons.calendar_month,
                        controller: _checkOutCtrl,
                        hintText: 'Tap to select',
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  ModernTextField(
                    label: 'Special Requests',
                    icon: Icons.message_outlined,
                    maxLines: 4,
                    hintText: 'Any special request (optional)',
                    controller: _messageCtrl,
                  ),

                  const SizedBox(height: 24),

                  _isLoading
                      ? const CircularProgressIndicator()
                      : GradientButton(
                          text: 'Submit Booking',
                          icon: Icons.send,
                          onPressed: _submitBooking,
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}