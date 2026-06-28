import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';

class BookingFormScreen extends StatefulWidget {
  final Map<String, dynamic> hostel;

  const BookingFormScreen({
    super.key,
    required this.hostel,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _checkInCtrl  = TextEditingController();
  final _checkOutCtrl = TextEditingController();
  final _messageCtrl  = TextEditingController();
  bool _isLoading = false;
  int _selectedRooms = 1;

  @override
  void dispose() {
    _checkInCtrl.dispose();
    _checkOutCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  int get _availableRooms =>
      (widget.hostel['availableRooms'] as num?)?.toInt() ?? 0;

  double get _pricePerRoom =>
      (widget.hostel['price'] as num?)?.toDouble() ?? 0;

  double get _totalPrice => _pricePerRoom * _selectedRooms;

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      ctrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  String? _validate() {
    if (_checkInCtrl.text.isEmpty)  return 'Please select a check-in date';
    if (_checkOutCtrl.text.isEmpty) return 'Please select a check-out date';

    final checkIn  = DateTime.tryParse(_checkInCtrl.text);
    final checkOut = DateTime.tryParse(_checkOutCtrl.text);
    if (checkIn == null || checkOut == null) return 'Invalid date format';
    if (!checkOut.isAfter(checkIn)) return 'Check-out must be after check-in';
    if (_availableRooms <= 0) return 'No rooms available for this hostel';
    if (_selectedRooms > _availableRooms) {
      return 'Only $_availableRooms rooms available';
    }
    return null;
  }

  Future<void> _submitBooking() async {
    final err = _validate();
    if (err != null) { _showError(err); return; }

    setState(() => _isLoading = true);

    try {
      await BookingService.createBooking(
        hostelId: widget.hostel['_id'],
        checkIn: _checkInCtrl.text,
        checkOut: _checkOutCtrl.text,
        guests: _selectedRooms,
        specialRequests: _messageCtrl.text.trim(),
      );

      if (!mounted) return;

      // Show success — booking is now PENDING owner approval.
      // Payment happens only AFTER the owner approves, from My Bookings.
      _showBookingRequestedDialog();
    } on ApiException catch (e) {
      _showError(e.message);
    } catch (_) {
      _showError('Could not connect to server. Check your network.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showBookingRequestedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle_outline,
                    color: Colors.green.shade600, size: 48),
              ),
              const SizedBox(height: 20),
              const Text(
                'Request Sent!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Text(
                'Your booking request for ${widget.hostel['name'] ?? 'the hostel'} has been submitted.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, height: 1.5),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule, color: Colors.amber.shade700, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Please wait up to 24 hours for the owner to approve your request. You can pay once it\'s approved.',
                        style: TextStyle(fontSize: 13, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Pop the dialog and then the booking form, back to detail
                    Navigator.pop(context); // close dialog
                    Navigator.pop(context); // close booking form
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff6c3df4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Got it',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.book_online, color: Colors.white, size: 54),
                  const SizedBox(height: 14),
                  Text(
                    hostelName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rs. ${_pricePerRoom.toStringAsFixed(0)} / room / day  •  $_availableRooms rooms available',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            // Approval info banner
            Container(
              margin: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Your request is sent to the owner for approval. Payment is required only after approval.',
                      style: TextStyle(fontSize: 13, height: 1.5),
                    ),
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
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_availableRooms <= 0)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No rooms currently available at this hostel.',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),

                  GestureDetector(
                    onTap: () => _pickDate(_checkInCtrl),
                    child: AbsorbPointer(
                      child: ModernTextField(
                        label: 'Check-in Date *',
                        icon: Icons.calendar_month,
                        controller: _checkInCtrl,
                        hintText: 'Tap to select',
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  GestureDetector(
                    onTap: () => _pickDate(_checkOutCtrl),
                    child: AbsorbPointer(
                      child: ModernTextField(
                        label: 'Check-out Date *',
                        icon: Icons.calendar_month,
                        controller: _checkOutCtrl,
                        hintText: 'Tap to select',
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  const Text(
                    'Number of Rooms *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xff374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bed_outlined, color: Color(0xff7c3aed), size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$_selectedRooms room${_selectedRooms > 1 ? 's' : ''}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          onPressed: _selectedRooms > 1
                              ? () => setState(() => _selectedRooms--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                          color: const Color(0xff7c3aed),
                        ),
                        Text(
                          '$_selectedRooms',
                          style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900,
                          ),
                        ),
                        IconButton(
                          onPressed: _selectedRooms < _availableRooms
                              ? () => setState(() => _selectedRooms++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                          color: const Color(0xff7c3aed),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$_availableRooms rooms available',
                    style: TextStyle(
                      color: _availableRooms > 0 ? Colors.green.shade700 : Colors.red,
                      fontSize: 12,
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

                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xff6c4df6).withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xff6c4df6).withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        _summaryRow('Room(s)', '$_selectedRooms'),
                        _summaryRow('Price per room', 'Rs. ${_pricePerRoom.toStringAsFixed(0)}'),
                        const Divider(height: 16),
                        _summaryRow(
                          'Total',
                          'Rs. ${_totalPrice.toStringAsFixed(0)}',
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : GradientButton(
                          text: 'Send Booking Request',
                          icon: Icons.send,
                          onPressed: () {
                            if (_availableRooms > 0) {
                              _submitBooking();
                            }
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.black87 : Colors.black54,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal ? const Color(0xff6c4df6) : Colors.black87,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600,
              fontSize: isTotal ? 15 : 13,
            ),
          ),
        ],
      ),
    );
  }
}