import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import 'kyc_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;

  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final user = await UserService.getProfile();
      setState(() {
        _user = user;
        _nameCtrl.text  = user['name']  ?? '';
        _phoneCtrl.text = user['phone'] ?? '';
      });
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load profile.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Name cannot be empty');
      return;
    }
    setState(() => _saving = true);
    try {
      final updated = await UserService.updateProfile(
        name:  _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
      );
      setState(() {
        _user    = updated;
        _editing = false;
      });
      _snack('Profile updated successfully');
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not update profile.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _profileItem(IconData icon, String title, Widget content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff6c4df6), Color(0xffb238e8)],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 4),
                content,
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _editDec(String label) => InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: Color(0xff7c3aed), width: 2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    final user     = _user ?? {};
    final name     = user['name']    ?? '';
    final email    = user['email']   ?? '';
    final phone    = user['phone']   ?? '';
    final role     = user['role']    ?? 'user';
    final kyc      = user['kycStatus'] ?? 'none';
    final initial  = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    final picPath  = user['profilePicture'] as String? ?? '';

    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'PROFILE',
            onBack: () => Navigator.pop(context),
          ),

          // ── Avatar + name header ──────────────────────────────────────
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
                CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.white,
                  backgroundImage: picPath.isNotEmpty
                      ? NetworkImage(ApiService.imageUrl(picPath))
                      : null,
                  child: picPath.isEmpty
                      ? Text(initial,
                          style: const TextStyle(
                            color: Color(0xff7c3aed),
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                          ))
                      : null,
                ),
                const SizedBox(height: 14),
                Text(name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                    )),
                const SizedBox(height: 5),
                Text(email,
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                // ── Edit toggle button ──────────────────────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      if (_editing) {
                        // Cancel — restore original values
                        _nameCtrl.text  = _user?['name']  ?? '';
                        _phoneCtrl.text = _user?['phone'] ?? '';
                      }
                      setState(() => _editing = !_editing);
                    },
                    icon: Icon(
                        _editing ? Icons.close : Icons.edit_outlined,
                        size: 16),
                    label: Text(_editing ? 'Cancel' : 'Edit Profile'),
                    style: TextButton.styleFrom(
                        foregroundColor: const Color(0xff7c3aed)),
                  ),
                ),
                const SizedBox(height: 4),

                // Name field — editable when _editing is true
                _profileItem(
                  Icons.person,
                  'Name',
                  _editing
                      ? TextField(
                          controller: _nameCtrl,
                          decoration: _editDec('Full Name'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15),
                        )
                      : Text(name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16)),
                ),

                // Phone field — editable
                _profileItem(
                  Icons.phone,
                  'Phone',
                  _editing
                      ? TextField(
                          controller: _phoneCtrl,
                          decoration: _editDec('Phone Number'),
                          keyboardType: TextInputType.phone,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15),
                        )
                      : Text(
                          phone.isNotEmpty ? phone : 'Not set',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16)),
                ),

                // Email — read only (not editable via this screen)
                _profileItem(
                  Icons.email,
                  'Email',
                  Text(email,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 16)),
                ),

                // Role
                _profileItem(
                  Icons.badge,
                  'Role',
                  Text(role.toUpperCase(),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 16)),
                ),

                // Save button (only visible in edit mode)
                if (_editing) ...[
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff6c4df6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Text('Save Changes'),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // KYC status card
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kyc == 'approved'
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: kyc == 'approved'
                          ? Colors.green.shade200
                          : Colors.orange.shade200,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: kyc == 'approved'
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(Icons.verified_user_outlined,
                            color: kyc == 'approved'
                                ? Colors.green
                                : Colors.orange),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('KYC Status',
                                style: TextStyle(color: Colors.black54)),
                            const SizedBox(height: 4),
                            Text(
                              kyc.toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: kyc == 'approved'
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (kyc == 'none' || kyc == 'rejected')
                        TextButton(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const KycScreen())),
                          child: const Text('Verify Now',
                              style: TextStyle(color: Colors.orange)),
                        ),
                    ],
                  ),
                ),

                // Settings
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen())),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(19),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        SizedBox(width: 62),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Settings',
                                  style: TextStyle(
                                      color: Colors.black54)),
                              Text('App Preferences',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Colors.black26),
                      ],
                    ),
                  ),
                ),

                // Logout
                ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}