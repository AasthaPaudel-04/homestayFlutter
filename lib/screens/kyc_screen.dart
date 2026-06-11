import 'package:flutter/material.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';

class KycScreen extends StatefulWidget {
  const KycScreen({super.key});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  String selectedDocType = "National ID (Citizenship)";
  bool _isSubmitted = false;
  bool _isLoading = false;
  String? _uploadedFileName;

  final List<String> docTypes = [
    "National ID (Citizenship)",
    "Passport",
    "Driving License",
    "Voter ID",
  ];

  void _simulateUpload() {
    setState(() {
      _uploadedFileName = "document_scan.jpg";
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Document uploaded successfully"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _submitKyc() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isSubmitted = true;
      });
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
              title: "KYC VERIFICATION",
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
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: const Column(
                children: [
                  Icon(Icons.verified_user, color: Colors.white, size: 56),
                  SizedBox(height: 14),
                  Text(
                    "Identity Verification",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Verify your identity to unlock full booking features",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            if (_isSubmitted)
              _buildSuccessCard()
            else
              _buildFormCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessCard() {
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
            child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
          ),
          const SizedBox(height: 18),
          const Text(
            "KYC Submitted!",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xff111827),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Your identity verification has been submitted and is under review. This usually takes 1-2 business days.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, height: 1.6),
          ),
          const SizedBox(height: 20),
          _statusChip("Under Review", Colors.orange),
          const SizedBox(height: 24),
          _stepRow(Icons.upload_file, "Document Uploaded", true),
          _stepRow(Icons.find_in_page, "Under Review", false),
          _stepRow(Icons.verified, "Verified", false),
          const SizedBox(height: 20),
          GradientButton(
            text: "Back to Profile",
            icon: Icons.arrow_back,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _stepRow(IconData icon, String label, bool done) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: done ? const Color(0xff6c4df6) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                color: done ? Colors.white : Colors.grey, size: 18),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: done ? const Color(0xff6c4df6) : Colors.black54,
            ),
          ),
          const Spacer(),
          if (done) const Icon(Icons.check, color: Colors.green, size: 18),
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
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildFormCard() {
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
          const Text(
            "Personal Details",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xff111827),
            ),
          ),
          const SizedBox(height: 16),
          const ModernTextField(
            label: "Full Name",
            icon: Icons.person_outline,
            hintText: "As on official document",
          ),
          const SizedBox(height: 14),
          const ModernTextField(
            label: "Date of Birth",
            icon: Icons.cake_outlined,
            hintText: "YYYY/MM/DD",
          ),
          const SizedBox(height: 14),
          const ModernTextField(
            label: "Phone Number",
            icon: Icons.phone_outlined,
          ),
          const SizedBox(height: 14),
          const ModernTextField(
            label: "Permanent Address",
            icon: Icons.location_on_outlined,
            maxLines: 2,
          ),
          const SizedBox(height: 22),
          const Text(
            "Document Verification",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: Color(0xff111827),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: selectedDocType,
            decoration: const InputDecoration(
              labelText: "Document Type",
              prefixIcon: Icon(Icons.badge_outlined, color: Color(0xff7c3aed)),
            ),
            items: docTypes
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) => setState(() => selectedDocType = v!),
          ),
          const SizedBox(height: 14),
          const ModernTextField(
            label: "Document Number",
            icon: Icons.numbers_outlined,
            hintText: "Enter ID number",
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: _simulateUpload,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xff6c4df6).withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _uploadedFileName != null
                      ? Colors.green
                      : const Color(0xff6c4df6).withOpacity(0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _uploadedFileName != null
                        ? Icons.check_circle
                        : Icons.upload_file,
                    color: _uploadedFileName != null
                        ? Colors.green
                        : const Color(0xff6c4df6),
                    size: 36,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _uploadedFileName ?? "Tap to upload document photo",
                    style: TextStyle(
                      color: _uploadedFileName != null
                          ? Colors.green
                          : const Color(0xff6c4df6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_uploadedFileName == null)
                    const Text(
                      "JPG, PNG or PDF • Max 5MB",
                      style: TextStyle(color: Colors.black38, fontSize: 12),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GradientButton(
                  text: "Submit KYC",
                  icon: Icons.send,
                  onPressed: _submitKyc,
                ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.lock, size: 14, color: Colors.black38),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  "Your data is encrypted and used only for verification purposes.",
                  style: TextStyle(color: Colors.black38, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
