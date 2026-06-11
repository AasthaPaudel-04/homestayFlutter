import 'package:flutter/material.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/app_brand_header.dart';
import 'owner_hostels_screen.dart';
import 'add_hostel_screen.dart';
import 'owner_booking_requests_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class OwnerDashboardScreen extends StatelessWidget {
  const OwnerDashboardScreen({super.key});

  void logout(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void openPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppBrandHeader(title: "OWNER PANEL"),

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
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hostel Owner Dashboard",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Manage hostels, bookings and user requests.",
                  style: TextStyle(color: Colors.white70, fontSize: 15),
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
                    title: "My Hostels",
                    subtitle: "View listings",
                    icon: Icons.home_work,
                    onTap: () => openPage(context, const OwnerHostelsScreen()),
                  ),
                  DashboardCard(
                    title: "Add Hostel",
                    subtitle: "Create listing",
                    icon: Icons.add_business,
                    onTap: () => openPage(context, const AddHostelScreen()),
                  ),
                  DashboardCard(
                    title: "Booking Requests",
                    subtitle: "Accept or reject",
                    icon: Icons.request_page,
                    onTap: () =>
                        openPage(context, const OwnerBookingRequestsScreen()),
                  ),
                  DashboardCard(
                    title: "Profile",
                    subtitle: "Owner details",
                    icon: Icons.person,
                    onTap: () => openPage(context, const ProfileScreen()),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: TextButton.icon(
              onPressed: () => logout(context),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                "Logout",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }
}