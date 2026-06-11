import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<dynamic> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // ── Fetch from GET /api/notifications ───────────────────────────────────────
  Future<void> _loadNotifications() async {
    setState(() => _loading = true);
    try {
      final list = await NotificationService.getNotifications();
      setState(() => _notifications = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load notifications.');
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── Mark all read via PUT /api/notifications/read-all ───────────────────────
  Future<void> _markAllRead() async {
    try {
      await NotificationService.markAllRead();
      _loadNotifications();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  // ── Delete one via DELETE /api/notifications/:id ─────────────────────────────
  Future<void> _delete(String id) async {
    try {
      await NotificationService.deleteNotification(id);
      _loadNotifications();
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'NOTIFICATIONS',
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'View your latest booking updates',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _markAllRead,
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? const Center(child: Text('No notifications'))
                    : RefreshIndicator(
                        onRefresh: _loadNotifications,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(18),
                          itemCount: _notifications.length,
                          itemBuilder: (context, index) {
                            final n = Map<String, dynamic>.from(
                                _notifications[index]);
                            final isRead = n['read'] == true; 
                            final title = n['title'] ?? '';
                            final message = n['message'] ?? '';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: isRead
                                    ? Colors.white
                                    : const Color(0xfff3f0ff),
                                borderRadius: BorderRadius.circular(22),
                                border: isRead
                                    ? null
                                    : Border.all(
                                        color: const Color(0xff7c3aed)
                                            .withOpacity(0.3)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.07),
                                    blurRadius: 18,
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
                                      color: const Color(0xff7c3aed)
                                          .withOpacity(0.12),
                                      borderRadius:
                                          BorderRadius.circular(15),
                                    ),
                                    child: const Icon(
                                      Icons.notifications,
                                      color: Color(0xff7c3aed),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (title.isNotEmpty)
                                          Text(
                                            title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        Text(
                                          message,
                                          style: const TextStyle(
                                              color: Colors.black54,
                                              fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close,
                                        color: Colors.black26, size: 18),
                                    onPressed: () => _delete(n['_id']),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}