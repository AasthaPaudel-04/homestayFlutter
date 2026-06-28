import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _bookingNotifs = true;
  bool _promoNotifs   = false;
  bool _emailNotifs   = true;
  bool _smsNotifs     = false;
  bool _darkMode      = false;
  String _language    = 'English';
  String _currency    = 'NPR (Rs.)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'SETTINGS',
            onBack: () => Navigator.pop(context),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 32, 22, 38),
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Settings',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('Customize your app experience',
                    style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _sectionHeader('Notifications'),
                _toggleTile(
                  icon: Icons.book_online,
                  iconColor: const Color(0xff6c4df6),
                  title: 'Booking Updates',
                  subtitle: 'Get notified on booking status changes',
                  value: _bookingNotifs,
                  onChanged: (v) => setState(() => _bookingNotifs = v),
                ),
                _toggleTile(
                  icon: Icons.local_offer_outlined,
                  iconColor: Colors.orange,
                  title: 'Promotions & Offers',
                  subtitle: 'Receive deals and discounts',
                  value: _promoNotifs,
                  onChanged: (v) => setState(() => _promoNotifs = v),
                ),
                _toggleTile(
                  icon: Icons.email_outlined,
                  iconColor: Colors.blue,
                  title: 'Email Notifications',
                  subtitle: 'Receive updates via email',
                  value: _emailNotifs,
                  onChanged: (v) => setState(() => _emailNotifs = v),
                ),
                _toggleTile(
                  icon: Icons.sms_outlined,
                  iconColor: Colors.green,
                  title: 'SMS Notifications',
                  subtitle: 'Receive updates via SMS',
                  value: _smsNotifs,
                  onChanged: (v) => setState(() => _smsNotifs = v),
                ),
                const SizedBox(height: 8),
                _sectionHeader('Appearance'),
                _toggleTile(
                  icon: Icons.dark_mode_outlined,
                  iconColor: Colors.indigo,
                  title: 'Dark Mode',
                  subtitle: 'Switch to dark theme',
                  value: _darkMode,
                  onChanged: (v) => setState(() => _darkMode = v),
                ),
                const SizedBox(height: 8),
                _sectionHeader('Preferences'),
                _dropdownTile(
                  icon: Icons.language,
                  iconColor: Colors.teal,
                  title: 'Language',
                  value: _language,
                  items: const ['English', 'Nepali'],
                  onChanged: (v) => setState(() => _language = v!),
                ),
                _dropdownTile(
                  icon: Icons.currency_rupee,
                  iconColor: Colors.green,
                  title: 'Currency',
                  value: _currency,
                  items: const ['NPR (Rs.)', 'USD (\$)', 'INR (₹)'],
                  onChanged: (v) => setState(() => _currency = v!),
                ),
                const SizedBox(height: 8),
                _sectionHeader('Account'),

                // ── Change Password — now calls the real API ──────────────
                _actionTile(
                  icon: Icons.lock_outline,
                  iconColor: Colors.purple,
                  title: 'Change Password',
                  onTap: _showChangePasswordSheet,
                ),

                _actionTile(
                  icon: Icons.delete_outline,
                  iconColor: Colors.red,
                  title: 'Delete Account',
                  titleColor: Colors.red,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Delete Account'),
                        content: const Text(
                            'Are you sure? This cannot be undone.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel')),
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Delete',
                                  style:
                                      TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'HOMESTAY v1.0.0',
                    style: TextStyle(
                        color: Colors.grey.shade400, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Change password bottom sheet ─────────────────────────────────────────────
  void _showChangePasswordSheet() {
    final currentCtrl = TextEditingController();
    final newCtrl     = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            Future<void> submit() async {
              if (currentCtrl.text.isEmpty || newCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')));
                return;
              }
              if (newCtrl.text != confirmCtrl.text) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('New passwords do not match')));
                return;
              }
              if (newCtrl.text.length < 6) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content:
                        Text('New password must be at least 6 characters')));
                return;
              }
              setSheet(() => saving = true);
              try {
                // ── PUT /api/users/change-password ──────────────────────
                await UserService.changePassword(
                  currentPassword: currentCtrl.text,
                  newPassword: newCtrl.text,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Password changed successfully'),
                        backgroundColor: Colors.green),
                  );
                }
              } on ApiException catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(e.message),
                          backgroundColor: Colors.red));
                }
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Could not change password.')));
                }
              } finally {
                if (ctx.mounted) setSheet(() => saving = false);
              }
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                  22,
                  22,
                  22,
                  MediaQuery.of(ctx).viewInsets.bottom + 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Change Password',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 20),
                  _passField(currentCtrl, 'Current Password'),
                  const SizedBox(height: 14),
                  _passField(newCtrl, 'New Password'),
                  const SizedBox(height: 14),
                  _passField(confirmCtrl, 'Confirm New Password'),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saving ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff6c4df6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Update Password'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _passField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon:
            const Icon(Icons.lock_outline, color: Color(0xff7c3aed)),
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: Color(0xff7c3aed), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(title,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xff6c4df6),
              letterSpacing: 0.5)),
    );
  }

  Widget _toggleTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        const TextStyle(fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: const TextStyle(
                        color: Colors.black45, fontSize: 12)),
              ],
            ),
          ),
          Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: const Color(0xff6c4df6)),
        ],
      ),
    );
  }

  Widget _dropdownTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Text(title,
                  style:
                      const TextStyle(fontWeight: FontWeight.w600))),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox(),
            style: const TextStyle(
                color: Color(0xff6c4df6),
                fontWeight: FontWeight.w600),
            items: items
                .map((item) =>
                    DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? Colors.black87)),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}