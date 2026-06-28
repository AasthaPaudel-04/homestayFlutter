import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/app_brand_header.dart';
import 'owner_hostels_screen.dart';
import 'add_hostel_screen.dart';
import 'owner_booking_requests_screen.dart';
import 'profile_screen.dart';
import 'notification_screen.dart';
import 'chat_screen.dart';
import 'login_screen.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    // Clears the stored JWT token properly
    await AuthService.logout();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openPage(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBrandHeader(title: 'OWNER PANEL'),

          Container(
            width: double.infinity,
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hostel Owner Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Manage hostels, bookings and user requests.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          // ── Grid ──────────────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  DashboardCard(
                    title: 'My Hostels',
                    subtitle: 'View listings',
                    icon: Icons.home_work,
                    onTap: () =>
                        _openPage(context, const OwnerHostelsScreen()),
                  ),
                  DashboardCard(
                    title: 'Add Hostel',
                    subtitle: 'Create listing',
                    icon: Icons.add_business,
                    onTap: () =>
                        _openPage(context, const AddHostelScreen()),
                  ),
                  DashboardCard(
                    title: 'Requests',
                    subtitle: 'Check booking requests',
                    icon: Icons.request_page,
                    onTap: () => _openPage(
                        context, const OwnerBookingRequestsScreen()),
                  ),
                  DashboardCard(
                    title: 'Messages',
                    subtitle: 'Chat with guests',
                    icon: Icons.chat_bubble_outline,
                    onTap: () =>
                        _openPage(context, const ChatListScreen()),
                  ),
                  DashboardCard(
                    title: 'Notifications',
                    subtitle: 'Recent updates',
                    icon: Icons.notifications_outlined,
                    onTap: () =>
                        _openPage(context, const NotificationScreen()),
                  ),
                  DashboardCard(
                    title: 'Profile',
                    subtitle: 'Owner details',
                    icon: Icons.person,
                    onTap: () =>
                        _openPage(context, const ProfileScreen()),
                  ),
                ],
              ),
            ),
          ),

          // ── Logout ────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: TextButton.icon(
              onPressed: () => _logout(context),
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