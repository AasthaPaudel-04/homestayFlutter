import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  int? _expandedIndex;
  bool _ticketSubmitted = false;
  bool _isLoading = false;

  // Ticket fields
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  String? _category;

  // User profile (loaded for ticket name/email)
  String _userName  = '';
  String _userEmail = '';

  static const List<String> _categories = [
    'Booking Issue',
    'Payment Problem',
    'KYC Verification',
    'Hostel Complaint',
    'Account Issue',
    'Other',
  ];

  final List<Map<String, String>> _faqs = [
    {
      'q': 'How do I book a hostel?',
      'a': 'Browse hostels, tap on one you like, then tap "Book Now". Fill in your details and submit. The owner will review and accept or reject your request.',
    },
    {
      'q': 'How long does booking approval take?',
      'a': 'Owners typically respond within 24–48 hours. You will receive a notification once your booking is accepted or rejected.',
    },
    {
      'q': 'Can I cancel my booking?',
      'a': 'Yes. Go to My Bookings, select the booking, and tap Cancel. Cancellation policies vary by hostel.',
    },
    {
      'q': 'What is KYC verification?',
      'a': 'KYC (Know Your Customer) is an identity verification process. You need to upload a valid government-issued ID.',
    },
    {
      'q': 'Which payment methods are accepted?',
      'a': 'We accept Khalti digital wallet, eSewa, bank transfer, and cash payment directly at the hostel.',
    },
    {
      'q': 'How do I contact the hostel owner?',
      'a': "Once your booking is accepted, the owner's contact details will be shared in the booking confirmation.",
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = await UserService.getProfile();
      if (mounted) {
        setState(() {
          _userName  = user['name'] ?? '';
          _userEmail = user['email'] ?? '';
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  String? _validateTicket() {
    if (_subjectCtrl.text.trim().isEmpty) return 'Please enter a subject';
    if (_subjectCtrl.text.trim().length < 5) return 'Subject is too short';
    if (_messageCtrl.text.trim().isEmpty)  return 'Please describe your issue';
    if (_messageCtrl.text.trim().length < 20) {
      return 'Please provide more detail (at least 20 characters)';
    }
    if (_category == null) return 'Please select a category';
    return null;
  }

  Future<void> _submitTicket() async {
    final err = _validateTicket();
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.red.shade600),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ContactService.sendContactRequest(
        name: _userName.isNotEmpty ? _userName : 'App User',
        email: _userEmail.isNotEmpty ? _userEmail : 'user@app',
        subject: '[${_category!}] ${_subjectCtrl.text.trim()}',
        message: _messageCtrl.text.trim(),
      );
      if (mounted) setState(() => _ticketSubmitted = true);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message),
                backgroundColor: Colors.red.shade600));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not submit ticket. Check your connection.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBrandHeader(
              showBack: true,
              title: 'HELP & SUPPORT',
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
              child: const Column(
                children: [
                  Icon(Icons.support_agent, color: Colors.white, size: 54),
                  SizedBox(height: 14),
                  Text(
                    'How can we help?',
                    style: TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Find answers or contact our support team',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _quickContactBtn(Icons.chat_bubble_outline, 'Live Chat', Colors.blue),
                      const SizedBox(width: 12),
                      _quickContactBtn(Icons.call_outlined, 'Call Us', Colors.green),
                      const SizedBox(width: 12),
                      _quickContactBtn(Icons.email_outlined, 'Email', Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 26),

                  const Text(
                    'Frequently Asked Questions',
                    style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xff111827),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(_faqs.length, (i) {
                    final isOpen = _expandedIndex == i;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _expandedIndex = isOpen ? null : i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isOpen
                              ? const Color(0xff6c4df6).withValues(alpha: 0.05)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isOpen
                                ? const Color(0xff6c4df6).withValues(alpha: 0.3)
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _faqs[i]['q']!,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: isOpen
                                            ? const Color(0xff6c4df6)
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    isOpen
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: isOpen
                                        ? const Color(0xff6c4df6)
                                        : Colors.black38,
                                  ),
                                ],
                              ),
                            ),
                            if (isOpen)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                child: Text(
                                  _faqs[i]['a']!,
                                  style: const TextStyle(color: Colors.black54, height: 1.6),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 26),

                  const Text(
                    'Still need help?',
                    style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xff111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Submit a support ticket and we\'ll get back to you within 24 hours.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 16),

                  if (_ticketSubmitted)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Column(
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Ticket submitted! We\'ll respond within 24 hours.',
                                  style: TextStyle(color: Colors.green),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => setState(() {
                                _ticketSubmitted = false;
                                _subjectCtrl.clear();
                                _messageCtrl.clear();
                                _category = null;
                              }),
                              child: const Text('Submit Another Ticket'),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Sender info
                          if (_userName.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xff6c4df6).withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.person_outline,
                                      size: 16, color: Color(0xff6c4df6)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Submitting as: $_userName ($_userEmail)',
                                      style: const TextStyle(
                                          fontSize: 12, color: Color(0xff6c4df6)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // Category
                          DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration: InputDecoration(
                              labelText: 'Category *',
                              prefixIcon: const Icon(Icons.category_outlined,
                                  color: Color(0xff7c3aed)),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                            ),
                            hint: const Text('Select a category'),
                            items: _categories
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) => setState(() => _category = v),
                          ),
                          const SizedBox(height: 14),

                          ModernTextField(
                            label: 'Subject *',
                            icon: Icons.subject,
                            hintText: 'Brief description of your issue',
                            controller: _subjectCtrl,
                          ),
                          const SizedBox(height: 14),
                          ModernTextField(
                            label: 'Message *',
                            icon: Icons.message_outlined,
                            maxLines: 5,
                            hintText: 'Describe your issue in detail...',
                            controller: _messageCtrl,
                          ),
                          const SizedBox(height: 20),
                          _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : GradientButton(
                                  text: 'Submit Ticket',
                                  icon: Icons.send,
                                  onPressed: _submitTicket,
                                ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickContactBtn(IconData icon, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w600, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
