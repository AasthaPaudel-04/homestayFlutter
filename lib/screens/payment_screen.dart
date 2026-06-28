import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';


class PaymentScreen extends StatefulWidget {
  final String hostelName;
  final String amount;      // display string e.g. "Rs. 5000"
  final String duration;    // display string e.g. "2 rooms — 2025-06-01"
  final String bookingId;   // real MongoDB _id

  const PaymentScreen({
    super.key,
    required this.hostelName,
    required this.amount,
    required this.duration,
    required this.bookingId,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'Khalti';
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    if (widget.bookingId.isEmpty) {
      _snack('Invalid booking. Please go back and try again.');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      if (_selectedMethod == 'Khalti') {
        await _handleKhalti();
      } else {
        await _handleCash();
      }
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Payment could not be processed. Please try again.');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  // ── Khalti: call backend → get payment_url → launch browser ─────────────
  Future<void> _handleKhalti() async {
    final result = await PaymentService.initiatePayment(widget.bookingId);

    final paymentUrl = result['payment_url'] as String?;
    if (paymentUrl == null || paymentUrl.isEmpty) {
      _snack('Could not get Khalti payment URL. Please try again.');
      return;
    }

    final uri = Uri.parse(paymentUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _snack('Could not open Khalti. Please check your browser settings.');
      return;
    }

    if (!mounted) return;

    // Show a confirmation sheet — user returns after paying in browser
    _showKhaltiReturnSheet();
  }

  void _showKhaltiReturnSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                color: const Color(0xff5C2D91).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wallet, color: Color(0xff5C2D91), size: 36),
            ),
            const SizedBox(height: 16),
            const Text('Complete Payment in Khalti',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            const Text(
              'A browser tab has opened for Khalti. After completing the payment, come back here and tap "I have paid".',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, height: 1.5),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // close sheet
                  _showPaymentPendingVerification();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff5C2D91),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('I have paid',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel — pay later',
                  style: TextStyle(color: Colors.black45)),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentPendingVerification() {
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
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.hourglass_top,
                    color: Colors.blue.shade600, size: 40),
              ),
              const SizedBox(height: 18),
              const Text('Payment Submitted',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              const Text(
                'Your Khalti payment is being verified. Your booking will be marked as paid once verification is complete. You can check the status in My Bookings.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, height: 1.5),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog
                    Navigator.pop(context); // close payment screen
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff6c3df4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Go to My Bookings',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Cash: confirm with backend, then show instructions ───────────────────
  Future<void> _handleCash() async {
    await PaymentService.confirmCashPayment(widget.bookingId);

    if (!mounted) return;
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
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.money, color: Colors.green.shade700, size: 40),
              ),
              const SizedBox(height: 18),
              const Text('Cash Payment Selected',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Text(
                'Please pay ${widget.amount} in cash directly at ${widget.hostelName} on or before your check-in date.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, height: 1.5),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_outlined,
                        color: Colors.amber, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your booking remains approved. The owner will confirm receipt of cash.',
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
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Understood',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBrandHeader(
              showBack: true,
              title: 'PAYMENT',
              onBack: () => Navigator.pop(context),
            ),

            // ── Hero ──────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 34, 22, 42),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff6c3df4), Color(0xff9b2ff3), Color(0xffc238e7)],
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.payment, color: Colors.white, size: 54),
                  const SizedBox(height: 14),
                  Text(
                    widget.hostelName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text('Amount Due',
                            style: TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          widget.amount,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900),
                        ),
                        Text(widget.duration,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Approval confirmed banner ─────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline,
                      color: Colors.green.shade700, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Your booking is approved! Complete your payment below to confirm your stay.',
                      style: TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),

            // ── Payment method card ───────────────────────────────────────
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
                  const Text(
                    'Select Payment Method',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Color(0xff111827)),
                  ),
                  const SizedBox(height: 16),

                  // Khalti
                  _methodTile(
                    name: 'Khalti',
                    icon: Icons.wallet,
                    color: const Color(0xff5C2D91),
                    desc: 'Pay securely via Khalti digital wallet',
                  ),
                  const SizedBox(height: 10),

                  // Cash
                  _methodTile(
                    name: 'Cash',
                    icon: Icons.money,
                    color: const Color(0xff059669),
                    desc: 'Pay in cash directly at the hostel',
                  ),

                  // Khalti info
                  if (_selectedMethod == 'Khalti') ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xff5C2D91).withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Color(0xff5C2D91), size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'You will be redirected to Khalti to complete payment. Return here afterwards.',
                              style: TextStyle(
                                  color: Color(0xff5C2D91), fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Cash info
                  if (_selectedMethod == 'Cash') ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Colors.green, size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pay the amount in cash on or before your check-in date. The owner will confirm receipt.',
                              style: TextStyle(
                                  color: Colors.green, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  _summaryRow('Hostel Rent', widget.amount),
                  _summaryRow('Duration', widget.duration),
                  _summaryRow('Service Fee', 'Rs. 0'),
                  const Divider(height: 24),
                  _summaryRow('Total', widget.amount, isTotal: true),
                  const SizedBox(height: 22),

                  _isProcessing
                      ? const Center(child: CircularProgressIndicator())
                      : GradientButton(
                          text: _selectedMethod == 'Khalti'
                              ? 'Pay with Khalti'
                              : 'Confirm Cash Payment',
                          icon: _selectedMethod == 'Khalti'
                              ? Icons.wallet
                              : Icons.money,
                          onPressed: _processPayment,
                        ),

                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock, size: 14, color: Colors.black38),
                      SizedBox(width: 6),
                      Text(
                        'Secured & encrypted payment',
                        style: TextStyle(color: Colors.black38, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _methodTile({
    required String name,
    required IconData icon,
    required Color color,
    required String desc,
  }) {
    final isSelected = _selectedMethod == name;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xff6c4df6).withValues(alpha: 0.06)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xff6c4df6) : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(desc,
                      style: const TextStyle(
                          color: Colors.black45, fontSize: 12)),
                ],
              ),
            ),
            Radio<String>(
              value: name,
              groupValue: _selectedMethod,
              activeColor: const Color(0xff6c4df6),
              onChanged: (v) => setState(() => _selectedMethod = v!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.black87 : Colors.black54,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal ? const Color(0xff6c4df6) : Colors.black87,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}