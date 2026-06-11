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
import 'wishlist_screen.dart';
import 'support_screen.dart';
import 'settings_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  String _userName = '';   // empty until loaded
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // ── GET /api/auth/me — fetch the logged-in user's name ──────────────────────
  Future<void> _loadUser() async {
    try {
      final user = await AuthService.getMe();
      if (mounted) {
        setState(() => _userName = user['name'] ?? '');
      }
    } on ApiException {
      // Token expired or invalid — send back to login
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (_) {
      // Network error — just leave name blank, don't crash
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

  void _openPage(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    // Show first name only — "Bikash Sharma" → "Bikash"
    final firstName = _userName.isNotEmpty
        ? _userName.split(' ').first
        : '';

    final greeting = firstName.isNotEmpty
        ? 'Hello, $firstName 👋'
        : 'Hello! 👋';

    return Scaffold(
      body: Column(
        children: [
          const AppBrandHeader(),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 30, 22, 38),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shows a shimmer-style placeholder while loading,
                // then the real name once fetched
                _loading
                    ? Container(
                        height: 34,
                        width: 200,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      )
                    : Text(
                        greeting,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                const SizedBox(height: 8),
                const Text(
                  'Find your perfect hostel today.',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 22),

                // Search bar — tapping navigates to the hostel list
                GestureDetector(
                  onTap: () => _openPage(const HostelListScreen()),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Search by hostel name or location...',
                            style: TextStyle(color: Colors.black45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                children: [
                  DashboardCard(
                    title: 'Explore Hostels',
                    subtitle: 'Browse available rooms',
                    icon: Icons.apartment,
                    onTap: () => _openPage(const HostelListScreen()),
                  ),
                  DashboardCard(
                    title: 'My Bookings',
                    subtitle: 'Track booking status',
                    icon: Icons.book_online,
                    onTap: () => _openPage(const MyBookingsScreen()),
                  ),
                  DashboardCard(
                    title: 'Wishlist',
                    subtitle: 'Saved hostels',
                    icon: Icons.favorite_outline,
                    onTap: () => _openPage(const WishlistScreen()),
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

          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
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