import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/app_brand_header.dart';
import 'hostel_list_screen.dart';
import 'my_bookings_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';
import 'kyc_screen.dart';
import 'support_screen.dart';
import 'settings_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  String _userName = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await AuthService.getMe();
      if (mounted) setState(() => _userName = user['name'] ?? '');
    } on ApiException {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (_) {
      // network error — leave blank
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openPage(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final firstName =
        _userName.isNotEmpty ? _userName.split(' ').first : '';
    final greeting =
        firstName.isNotEmpty ? 'Hello, $firstName 👋' : 'Hello! 👋';

    return Scaffold(
      body: Column(
        children: [
          const AppBrandHeader(),

          // ── Gradient header — reduced padding to prevent overflow ────────
          Container(
            width: double.infinity,
            // fromLTRB: left, top, right, bottom — reduced top & bottom
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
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
                  BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting — placeholder box while loading
                _loading
                    ? Container(
                        height: 28,
                        width: 180,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      )
                    : Text(
                        greeting,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                const SizedBox(height: 4),
                const Text(
                  'Find your perfect hostel today.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),

                // Search bar
                GestureDetector(
                  onTap: () => _openPage(const HostelListScreen()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Search by hostel name or location...',
                            style: TextStyle(
                                color: Colors.black45, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Grid — uses Expanded so it fills remaining space ─────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                // childAspectRatio > 1 makes cards shorter (wider than tall)
                childAspectRatio: 1.1,
                children: [
                  DashboardCard(
                    title: 'Explore',
                    subtitle: 'Browse hostels',
                    icon: Icons.apartment,
                    onTap: () => _openPage(const HostelListScreen()),
                  ),
                  DashboardCard(
                    title: 'My Bookings',
                    subtitle: 'Track status',
                    icon: Icons.book_online,
                    onTap: () => _openPage(const MyBookingsScreen()),
                  ),
                  DashboardCard(
                    title: 'KYC Verify',
                    subtitle: 'Identity check',
                    icon: Icons.verified_user_outlined,
                    onTap: () => _openPage(const KycScreen()),
                  ),
                  DashboardCard(
                    title: 'Notifications',
                    subtitle: 'Recent updates',
                    icon: Icons.notifications,
                    onTap: () => _openPage(const NotificationScreen()),
                  ),
                  DashboardCard(
                    title: 'Profile',
                    subtitle: 'Manage account',
                    icon: Icons.person,
                    onTap: () => _openPage(const ProfileScreen()),
                  ),
                  DashboardCard(
                    title: 'Help & Support',
                    subtitle: 'FAQ & contact us',
                    icon: Icons.support_agent_outlined,
                    onTap: () => _openPage(const SupportScreen()),
                  ),
                  DashboardCard(
                    title: 'Settings',
                    subtitle: 'App preferences',
                    icon: Icons.settings_outlined,
                    onTap: () => _openPage(const SettingsScreen()),
                  ),
                ],
              ),
            ),
          ),

          // ── Logout button ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: TextButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }
}