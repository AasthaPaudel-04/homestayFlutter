import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  // ── Server-loaded KYC state ──────────────────────────────────────────────
  // 'none' | 'pending' | 'approved' | 'rejected'
  String _kycStatus        = 'none';
  String _rejectionReason  = '';
  bool   _loadingStatus    = true;

  // ── Form state ───────────────────────────────────────────────────────────
  String _selectedDocType = 'National ID (Citizenship)';
  bool   _isLoading       = false;

  Uint8List? _kycBytes;
  String?    _kycFileName;

  final _nameCtrl    = TextEditingController();
  final _dobCtrl     = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _docNumCtrl  = TextEditingController();

  final List<String> _docTypes = [
    'National ID (Citizenship)',
    'Passport',
    'Driving License',
    'Voter ID',
  ];

  @override
  void initState() {
    super.initState();
    _loadKycStatus();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _docNumCtrl.dispose();
    super.dispose();
  }

  // ── Load actual KYC status from server ───────────────────────────────────
  Future<void> _loadKycStatus() async {
    setState(() => _loadingStatus = true);
    try {
      final data = await ApiService.get('/users/profile');
      final user = data['user'] as Map<String, dynamic>? ?? {};
      setState(() {
        _kycStatus       = user['kycStatus'] as String? ?? 'none';
        _rejectionReason = user['kycRejectionReason'] as String? ?? '';

        // Pre-fill form fields from previously submitted data so the user
        // doesn't have to re-enter everything on resubmission.
        _nameCtrl.text    = user['kycFullName']      as String? ?? '';
        _dobCtrl.text     = user['kycDateOfBirth']   as String? ?? '';
        _phoneCtrl.text   = user['phone']            as String? ?? '';
        _addressCtrl.text = user['kycAddress']       as String? ?? '';
        _docNumCtrl.text  = user['kycDocumentNumber'] as String? ?? '';
        if ((user['kycDocumentType'] as String? ?? '').isNotEmpty) {
          _selectedDocType = user['kycDocumentType'] as String;
        }
      });
    } catch (_) {
      // Network error — default to 'none' so the form is still usable
    } finally {
      if (mounted) setState(() => _loadingStatus = false);
    }
  }

  // ── File picker ───────────────────────────────────────────────────────────
  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null) return;
    final picked = result.files.single;
    if (picked.bytes == null) {
      _snack('Could not read file. Try again.', isError: true);
      return;
    }
    setState(() {
      _kycBytes    = picked.bytes;
      _kycFileName = picked.name;
    });
  }

  String? _validateFields() {
    if (_nameCtrl.text.trim().isEmpty) return 'Please enter your full name';
    if (_dobCtrl.text.trim().isEmpty)  return 'Please enter your date of birth';
    final dobRegex = RegExp(r'^\d{4}/\d{2}/\d{2}$');
    if (!dobRegex.hasMatch(_dobCtrl.text.trim())) {
      return 'Date of birth must be YYYY/MM/DD format';
    }
    if (_phoneCtrl.text.trim().isEmpty)   return 'Please enter your phone number';
    if (_addressCtrl.text.trim().isEmpty) return 'Please enter your address';
    if (_docNumCtrl.text.trim().isEmpty)  return 'Please enter your document number';
    if (_kycBytes == null) return 'Please upload your KYC document';
    return null;
  }

  // ── Submit / Resubmit ─────────────────────────────────────────────────────
  Future<void> _submitKyc() async {
    final err = _validateFields();
    if (err != null) { _snack(err, isError: true); return; }

    setState(() => _isLoading = true);
    try {
      // PUT /api/users/kyc  (dedicated endpoint that accepts kycDocument field)
      await ApiService.putMultipartBytes(
        path: '/users/kyc',
        fileBytes: _kycBytes!,
        fileName: _kycFileName!,
        fileField: 'kycDocument',
        fields: {
          'kycFullName':       _nameCtrl.text.trim(),
          'kycDateOfBirth':    _dobCtrl.text.trim(),
          'phone':             _phoneCtrl.text.trim(),
          'kycAddress':        _addressCtrl.text.trim(),
          'kycDocumentType':   _selectedDocType,
          'kycDocumentNumber': _docNumCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      // Reload to show the actual server status ('pending')
      await _loadKycStatus();
    } on ApiException catch (e) {
      _snack(e.message, isError: true);
    } catch (_) {
      _snack('Could not submit KYC. Check your connection.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade600 : Colors.green,
    ));
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBrandHeader(
              showBack: true,
              title: 'KYC VERIFICATION',
              onBack: () => Navigator.pop(context),
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff6c3df4),
                    Color(0xff9b2ff3),
                    Color(0xffc238e7),
                  ],
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.verified_user, color: Colors.white, size: 44),
                  SizedBox(height: 8),
                  Text(
                    'Identity Verification',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Verify your identity to unlock full booking features',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            if (_loadingStatus)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_kycStatus == 'approved')
              _buildApprovedCard()
            else if (_kycStatus == 'pending')
              _buildPendingCard()
            else if (_kycStatus == 'rejected')
              _buildRejectedCard()
            else
              _buildFormCard(),
          ],
        ),
      ),
    );
  }

  // ── Already approved ──────────────────────────────────────────────────────
  Widget _buildApprovedCard() {
    return Container(
      margin: const EdgeInsets.all(22),
      padding: const EdgeInsets.all(28),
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
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.verified, color: Colors.green.shade600, size: 48),
          ),
          const SizedBox(height: 16),
          const Text('Identity Verified!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          const Text(
            'Your KYC has been approved. You have full access to all features.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, height: 1.6),
          ),
          const SizedBox(height: 18),
          _statusChip('Approved', Colors.green),
          const SizedBox(height: 22),
          _stepRow(Icons.upload_file,  'Document Uploaded', done: true),
          _stepRow(Icons.find_in_page, 'Under Review',      done: true),
          _stepRow(Icons.verified,     'Verified',          done: true),
          const SizedBox(height: 22),
          GradientButton(
            text: 'Back to Profile',
            icon: Icons.arrow_back,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // ── Submitted, waiting for review ─────────────────────────────────────────
  Widget _buildPendingCard() {
    return Container(
      margin: const EdgeInsets.all(22),
      padding: const EdgeInsets.all(28),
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
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.hourglass_top,
                color: Colors.orange.shade600, size: 48),
          ),
          const SizedBox(height: 16),
          const Text('KYC Under Review',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          const Text(
            'Your application has been submitted and is being reviewed.\nThis usually takes 1–2 business days.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, height: 1.6),
          ),
          const SizedBox(height: 18),
          _statusChip('Under Review', Colors.orange),
          const SizedBox(height: 22),
          _stepRow(Icons.upload_file,  'Document Uploaded', done: true),
          _stepRow(Icons.find_in_page, 'Under Review',      done: false, active: true),
          _stepRow(Icons.verified,     'Verified',          done: false),
          const SizedBox(height: 22),
          GradientButton(
            text: 'Back to Profile',
            icon: Icons.arrow_back,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // ── Rejected — let user resubmit ──────────────────────────────────────────
  Widget _buildRejectedCard() {
    return Column(
      children: [
        // Rejection notice
        Container(
          margin: const EdgeInsets.fromLTRB(22, 22, 22, 0),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.red.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.cancel, color: Colors.red.shade600, size: 38),
              ),
              const SizedBox(height: 12),
              const Text('KYC Rejected',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.red)),
              const SizedBox(height: 8),
              if (_rejectionReason.isNotEmpty) ...[
                const Text('Reason:',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: Colors.black54)),
                const SizedBox(height: 4),
                Text(
                  _rejectionReason,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.black54, height: 1.5),
                ),
                const SizedBox(height: 12),
              ],
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Please fix the issue and resubmit your KYC below.',
                        style: TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Show the form again for resubmission
        _buildFormCard(isResubmission: true),
      ],
    );
  }

  // ── Main form ─────────────────────────────────────────────────────────────
  Widget _buildFormCard({bool isResubmission = false}) {
    return Container(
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
          if (isResubmission) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.refresh, color: Colors.blue, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Update the details below and upload a new document to resubmit.',
                      style: TextStyle(color: Colors.blue, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const Text('Personal Details',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Color(0xff111827))),
          const SizedBox(height: 14),
          ModernTextField(
            label: 'Full Name *',
            icon: Icons.person_outline,
            hintText: 'As on official document',
            controller: _nameCtrl,
          ),
          const SizedBox(height: 12),
          ModernTextField(
            label: 'Date of Birth *',
            icon: Icons.cake_outlined,
            hintText: 'YYYY/MM/DD',
            controller: _dobCtrl,
            keyboardType: TextInputType.datetime,
          ),
          const SizedBox(height: 12),
          ModernTextField(
            label: 'Phone Number *',
            icon: Icons.phone_outlined,
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          ModernTextField(
            label: 'Permanent Address *',
            icon: Icons.location_on_outlined,
            maxLines: 2,
            controller: _addressCtrl,
          ),
          const SizedBox(height: 18),

          const Text('Document Verification',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Color(0xff111827))),
          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: _selectedDocType,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Document Type *',
              prefixIcon: const Icon(Icons.badge_outlined,
                  color: Color(0xff7c3aed)),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: Color(0xff7c3aed), width: 2),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            items: _docTypes
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) => setState(() => _selectedDocType = v!),
          ),
          const SizedBox(height: 12),

          ModernTextField(
            label: 'Document Number *',
            icon: Icons.numbers_outlined,
            hintText: 'Enter ID number',
            controller: _docNumCtrl,
          ),
          const SizedBox(height: 16),

          // File picker
          GestureDetector(
            onTap: _pickDocument,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xff6c4df6).withOpacity(0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _kycBytes != null
                      ? Colors.green
                      : const Color(0xff6c4df6).withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _kycBytes != null ? Icons.check_circle : Icons.upload_file,
                    color: _kycBytes != null
                        ? Colors.green
                        : const Color(0xff6c4df6),
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _kycFileName ?? 'Tap to upload document photo *',
                    style: TextStyle(
                      color: _kycBytes != null
                          ? Colors.green
                          : const Color(0xff6c4df6),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_kycBytes == null)
                    const Text(
                      'JPG, PNG or PDF • Max 5MB',
                      style: TextStyle(color: Colors.black38, fontSize: 11),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GradientButton(
                  text: isResubmission ? 'Resubmit KYC' : 'Submit KYC',
                  icon: Icons.send,
                  onPressed: _submitKyc,
                ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(Icons.lock, size: 13, color: Colors.black38),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Your data is encrypted and used only for verification.',
                  style: TextStyle(color: Colors.black38, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepRow(IconData icon, String label,
      {required bool done, bool active = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: done
                  ? const Color(0xff6c4df6)
                  : active
                      ? Colors.orange.shade100
                      : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                color: done
                    ? Colors.white
                    : active
                        ? Colors.orange
                        : Colors.grey,
                size: 18),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: done
                  ? const Color(0xff6c4df6)
                  : active
                      ? Colors.orange
                      : Colors.black38,
            ),
          ),
          const Spacer(),
          if (done)
            const Icon(Icons.check, color: Colors.green, size: 18)
          else if (active)
            SizedBox(
              height: 14,
              width: 14,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.orange.shade400),
            ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}