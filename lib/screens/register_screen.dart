import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';
import 'user_dashboard_screen.dart';
import 'owner_dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // ── Shared fields ────────────────────────────────────────────────────────────
  final _nameCtrl         = TextEditingController();
  final _emailCtrl        = TextEditingController();
  final _phoneCtrl        = TextEditingController();
  final _passwordCtrl     = TextEditingController();

  // ── Owner-only fields ────────────────────────────────────────────────────────
  final _businessNameCtrl    = TextEditingController();
  final _businessAddressCtrl = TextEditingController();

  String _selectedRole = 'User';
  bool _isLoading = false;

  // KYC document chosen by the user
  File?   _kycFile;        // mobile/desktop
  String? _kycFileName;    // just for display

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _businessNameCtrl.dispose();
    _businessAddressCtrl.dispose();
    super.dispose();
  }

  // ── Pick KYC document (PDF or image) ────────────────────────────────────────
  Future<void> _pickKycDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result == null) return;

    final picked = result.files.single;
    setState(() {
      _kycFileName = picked.name;
      if (!kIsWeb && picked.path != null) {
        _kycFile = File(picked.path!);
      }
    });
  }

  // ── Register ─────────────────────────────────────────────────────────────────
  Future<void> _register() async {
    // Basic validation
    if (_nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _passwordCtrl.text.isEmpty ||
        _phoneCtrl.text.trim().isEmpty) {
      _showError('Please fill in all required fields');
      return;
    }

    if (_selectedRole == 'Hostel Owner') {
      if (_businessNameCtrl.text.trim().isEmpty ||
          _businessAddressCtrl.text.trim().isEmpty) {
        _showError('Please enter your business name and address');
        return;
      }
      if (_kycFile == null) {
        _showError('Please upload your KYC document (ID card / citizenship)');
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      if (_selectedRole == 'Hostel Owner') {
        // ── POST /api/auth/register-owner ──────────────────────────────────────
        await AuthService.registerOwner(
          name:            _nameCtrl.text.trim(),
          email:           _emailCtrl.text.trim(),
          password:        _passwordCtrl.text,
          phone:           _phoneCtrl.text.trim(),
          businessName:    _businessNameCtrl.text.trim(),
          businessAddress: _businessAddressCtrl.text.trim(),
          kycDocument:     _kycFile!,
        );

        if (!mounted) return;

        // Owner is created but KYC is pending — inform them before navigating
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: const Text('Registration Submitted'),
            content: const Text(
              'Your owner account has been created.\n\n'
              'Your KYC document is under review. '
              'An admin will approve your account before you can list hostels. '
              'You can log in now and check your KYC status in your profile.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OwnerDashboardScreen()),
        );
      } else {
        // ── POST /api/auth/register ────────────────────────────────────────────
        await AuthService.register(
          name:     _nameCtrl.text.trim(),
          email:    _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          phone:    _phoneCtrl.text.trim(),
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registered successfully! Welcome to HOMESTAY.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const UserDashboardScreen()),
        );
      }
    } on ApiException catch (e) {
      _showError(e.message); // e.g. "Email already registered"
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
    final isOwner = _selectedRole == 'Hostel Owner';

    return Scaffold(
      backgroundColor: const Color(0xfff7f7fb),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 58, 20, 42),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff6c3df4),
                    Color(0xff9b2ff3),
                    Color(0xffc238e7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Create Account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),

            // ── Form card ────────────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(22, 24, 22, 24),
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
                children: [
                  const Text(
                    'Join HOMESTAY',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xff111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isOwner
                        ? 'Register as a hostel owner'
                        : 'Create your account to start booking',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),

                  // ── Role selector — shown first so the form adapts ────────────
                  DropdownButtonFormField<String>(
                    initialValue: _selectedRole,
                    decoration: InputDecoration(
                      labelText: 'Register As',
                      prefixIcon: const Icon(
                        Icons.badge_outlined,
                        color: Color(0xff7c3aed),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'User', child: Text('User')),
                      DropdownMenuItem(
                          value: 'Hostel Owner',
                          child: Text('Hostel Owner')),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedRole = value!),
                  ),
                  const SizedBox(height: 15),

                  // ── Shared fields ─────────────────────────────────────────────
                  ModernTextField(
                    label: 'Full Name',
                    icon: Icons.person_outline,
                    controller: _nameCtrl,
                  ),
                  const SizedBox(height: 15),

                  ModernTextField(
                    label: 'Email',
                    icon: Icons.email_outlined,
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 15),

                  ModernTextField(
                    label: 'Phone Number',
                    icon: Icons.phone_outlined,
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 15),

                  ModernTextField(
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    controller: _passwordCtrl,
                  ),

                  // ── Owner-only fields (shown only when Hostel Owner selected) ──
                  if (isOwner) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Business Details',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xff7c3aed),
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    ModernTextField(
                      label: 'Business Name',
                      icon: Icons.business,
                      controller: _businessNameCtrl,
                    ),
                    const SizedBox(height: 15),

                    ModernTextField(
                      label: 'Business Address',
                      icon: Icons.location_on_outlined,
                      controller: _businessAddressCtrl,
                    ),
                    const SizedBox(height: 20),

                    // KYC document upload button
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'KYC Document',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xff7c3aed),
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Upload your citizenship card, passport, or national ID (PDF, JPG, PNG)',
                        style: TextStyle(color: Colors.black45, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 12),

                    GestureDetector(
                      onTap: _pickKycDocument,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 18, horizontal: 16),
                        decoration: BoxDecoration(
                          color: _kycFileName != null
                              ? Colors.green.shade50
                              : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _kycFileName != null
                                ? Colors.green.shade300
                                : const Color(0xff7c3aed).withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _kycFileName != null
                                  ? Icons.check_circle
                                  : Icons.upload_file,
                              color: _kycFileName != null
                                  ? Colors.green
                                  : const Color(0xff7c3aed),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _kycFileName ?? 'Tap to upload KYC document',
                                style: TextStyle(
                                  color: _kycFileName != null
                                      ? Colors.green.shade700
                                      : Colors.black45,
                                  fontWeight: _kycFileName != null
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (_kycFileName != null)
                              GestureDetector(
                                onTap: () => setState(() {
                                  _kycFile = null;
                                  _kycFileName = null;
                                }),
                                child: const Icon(Icons.close,
                                    color: Colors.black38, size: 18),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Info banner for owner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.orange.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Colors.orange, size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Your account will be created immediately but you can only list hostels after an admin approves your KYC.',
                              style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 12,
                                  height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  _isLoading
                      ? const CircularProgressIndicator()
                      : GradientButton(
                          text: isOwner
                              ? 'Register as Owner'
                              : 'Register',
                          icon: Icons.person_add_alt_1,
                          onPressed: _register,
                        ),

                  const SizedBox(height: 14),

                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Already have an account? Login',
                      style: TextStyle(
                        color: Color(0xff7c3aed),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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