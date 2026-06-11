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

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ── Fetch from GET /api/users/profile ────────────────────────────────────────
  Future<void> _loadProfile() async {
    try {
      final user = await UserService.getProfile();
      setState(() => _user = user);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load profile.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────────
  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _profileItem(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    final user = _user ?? {};
    final name = user['name'] ?? 'User';
    final email = user['email'] ?? '';
    final phone = user['phone'] ?? '';
    final role = user['role'] ?? 'user';
    final kycStatus = user['kycStatus'] ?? 'none';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    final profilePic = user['profilePicture'] as String? ?? '';

    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'PROFILE',
            onBack: () => Navigator.pop(context),
          ),

          // ── Avatar + name header ──────────────────────────────────────────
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
                  backgroundImage: profilePic.isNotEmpty
                      ? NetworkImage(ApiService.imageUrl(profilePic))
                      : null,
                  child: profilePic.isEmpty
                      ? Text(
                          initial,
                          style: const TextStyle(
                            color: Color(0xff7c3aed),
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 14),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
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
                _profileItem(Icons.person, 'Name', name),
                _profileItem(Icons.email, 'Email', email),
                _profileItem(Icons.phone, 'Phone',
                    phone.isNotEmpty ? phone : 'Not set'),
                _profileItem(Icons.badge, 'Role', role.toUpperCase()),

                const SizedBox(height: 8),

                // KYC status card
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kycStatus == 'approved'
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: kycStatus == 'approved'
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
                          color: kycStatus == 'approved'
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          Icons.verified_user_outlined,
                          color: kycStatus == 'approved'
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('KYC Status',
                                style:
                                    TextStyle(color: Colors.black54)),
                            const SizedBox(height: 4),
                            Text(
                              kycStatus.toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                color: kycStatus == 'approved'
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (kycStatus == 'none' || kycStatus == 'rejected')
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const KycScreen()),
                            );
                          },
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
                          color: Colors.black.withOpacity(0.06),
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
                              colors: [
                                Color(0xff6c4df6),
                                Color(0xffb238e8)
                              ],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.settings_outlined,
                              color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Settings',
                                  style:
                                      TextStyle(color: Colors.black54)),
                              SizedBox(height: 4),
                              Text('App Preferences',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: Colors.black26),
                      ],
                    ),
                  ),
                ),

                // Logout button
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