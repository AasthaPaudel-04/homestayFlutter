import 'package:flutter/material.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';
import 'booking_confirmation_screen.dart';

class PaymentScreen extends StatefulWidget {
  final String hostelName;
  final String amount;
  final String duration;

  const PaymentScreen({
    super.key,
    required this.hostelName,
    required this.amount,
    this.duration = "1 month",
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedMethod = "eSewa";
  bool _isProcessing = false;

  final List<Map<String, dynamic>> paymentMethods = [
    {
      "name": "eSewa",
      "icon": Icons.account_balance_wallet,
      "color": const Color(0xff60BB46),
      "desc": "Pay via eSewa wallet",
    },
    {
      "name": "Khalti",
      "icon": Icons.wallet,
      "color": const Color(0xff5C2D91),
      "desc": "Pay via Khalti digital wallet",
    },
    {
      "name": "Bank Transfer",
      "icon": Icons.account_balance,
      "color": const Color(0xff1A56DB),
      "desc": "Direct bank transfer",
    },
    {
      "name": "Cash",
      "icon": Icons.money,
      "color": const Color(0xff059669),
      "desc": "Pay in cash at hostel",
    },
  ];

  void _processPayment() {
    setState(() => _isProcessing = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingConfirmationScreen(
            hostelName: widget.hostelName,
            amount: widget.amount,
            paymentMethod: selectedMethod,
            duration: widget.duration,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBrandHeader(
              showBack: true,
              title: "PAYMENT",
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
                  const Icon(Icons.payment, color: Colors.white, size: 54),
                  const SizedBox(height: 14),
                  Text(
                    widget.hostelName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Amount Due",
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.amount,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          "for ${widget.duration}",
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 13),
                        ),
                      ],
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
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Select Payment Method",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff111827),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...paymentMethods.map((method) {
                    final isSelected = selectedMethod == method["name"];
                    return GestureDetector(
                      onTap: () =>
                          setState(() => selectedMethod = method["name"]),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xff6c4df6).withOpacity(0.06)
                              : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xff6c4df6)
                                : Colors.grey.shade200,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                color: (method["color"] as Color)
                                    .withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                method["icon"] as IconData,
                                color: method["color"] as Color,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    method["name"] as String,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    method["desc"] as String,
                                    style: const TextStyle(
                                        color: Colors.black45, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Radio<String>(
                              value: method["name"] as String,
                              groupValue: selectedMethod,
                              activeColor: const Color(0xff6c4df6),
                              onChanged: (v) =>
                                  setState(() => selectedMethod = v!),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (selectedMethod == "Bank Transfer") ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Bank Transfer Details",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text("Bank: Nepal Bank Ltd"),
                          Text("Account: 0123456789"),
                          Text("Name: HomeStay Nepal Pvt. Ltd"),
                          SizedBox(height: 8),
                          ModernTextField(
                            label: "Transaction Reference",
                            icon: Icons.receipt_long_outlined,
                            hintText: "Enter bank transaction ID",
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _summaryRow("Hostel Rent", widget.amount),
                  _summaryRow("Duration", widget.duration),
                  _summaryRow("Service Fee", "Rs. 0"),
                  const Divider(height: 24),
                  _summaryRow("Total", widget.amount, isTotal: true),
                  const SizedBox(height: 22),
                  _isProcessing
                      ? const Center(child: CircularProgressIndicator())
                      : GradientButton(
                          text: "Pay Now",
                          icon: Icons.lock,
                          onPressed: _processPayment,
                        ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock, size: 14, color: Colors.black38),
                      SizedBox(width: 6),
                      Text(
                        "Secured & encrypted payment",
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
