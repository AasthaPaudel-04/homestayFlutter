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
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await NotificationService.getNotifications();
      setState(() => _notifications = list);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load notifications.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── PUT /api/notifications/read-all ─────────────────────────────────────────
  Future<void> _markAllRead() async {
    try {
      await NotificationService.markAllRead();
      // Update local state immediately so UI reflects change without re-fetch
      setState(() {
        _notifications = _notifications.map((n) {
          final copy = Map<String, dynamic>.from(n as Map);
          copy['read'] = true;
          return copy;
        }).toList();
      });
      _snack('All notifications marked as read');
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  // ── PUT /api/notifications/:id/read ─────────────────────────────────────────
  Future<void> _markOneRead(String id, int index) async {
    try {
      await NotificationService.markAsRead(id);
      setState(() {
        final copy = Map<String, dynamic>.from(_notifications[index] as Map);
        copy['read'] = true;
        _notifications[index] = copy;
      });
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  // ── DELETE /api/notifications/:id ───────────────────────────────────────────
  Future<void> _delete(String id) async {
    try {
      await NotificationService.deleteNotification(id);
      setState(() =>
          _notifications.removeWhere((n) => (n as Map)['_id'] == id));
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  int get _unreadCount =>
      _notifications.where((n) => (n as Map)['read'] != true).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f7fb),
      body: Column(
        children: [
          // ── Back header ───────────────────────────────────────────────────
          AppBrandHeader(
            showBack: true,
            title: 'NOTIFICATIONS',
            onBack: () => Navigator.pop(context),
          ),

          // ── Gradient section — compact padding ────────────────────────────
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
              ),
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _loading
                            ? 'Loading...'
                            : '$_unreadCount unread',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                // ── Mark all read button ──────────────────────────────────
                if (!_loading && _unreadCount > 0)
                  TextButton(
                    onPressed: _markAllRead,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(
                          color: Colors.white, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),

          // ── Notification list ─────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_none,
                                size: 64,
                                color: Colors.grey.shade300),
                            const SizedBox(height: 14),
                            const Text('No notifications',
                                style: TextStyle(
                                    color: Colors.black38,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                              16, 16, 16, 24),
                          itemCount: _notifications.length,
                          itemBuilder: (context, index) {
                            final n = Map<String, dynamic>.from(
                                _notifications[index] as Map);
                            // ── KEY FIX: backend field is 'read' not 'isRead'
                            final isRead = n['read'] == true;
                            final title = n['title'] ?? '';
                            final message = n['message'] ?? '';
                            final id = n['_id'] ?? '';

                            return GestureDetector(
                              // Tap to mark as read
                              onTap: isRead
                                  ? null
                                  : () => _markOneRead(id, index),
                              child: Container(
                                margin:
                                    const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isRead
                                      ? Colors.white
                                      : const Color(0xfff3f0ff),
                                  borderRadius:
                                      BorderRadius.circular(18),
                                  border: isRead
                                      ? null
                                      : Border.all(
                                          color: const Color(0xff7c3aed)
                                              .withValues(alpha: 0.25)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    // Unread dot indicator
                                    Container(
                                      height: 44,
                                      width: 44,
                                      decoration: BoxDecoration(
                                        color: isRead
                                            ? Colors.grey.shade100
                                            : const Color(0xff7c3aed)
                                                .withValues(alpha: 0.12),
                                        borderRadius:
                                            BorderRadius.circular(13),
                                      ),
                                      child: Stack(
                                        children: [
                                          Center(
                                            child: Icon(
                                              Icons.notifications,
                                              color: isRead
                                                  ? Colors.grey
                                                  : const Color(
                                                      0xff7c3aed),
                                              size: 22,
                                            ),
                                          ),
                                          if (!isRead)
                                            Positioned(
                                              top: 6,
                                              right: 6,
                                              child: Container(
                                                height: 8,
                                                width: 8,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xff7c3aed),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (title.isNotEmpty)
                                            Text(
                                              title,
                                              style: TextStyle(
                                                fontWeight: isRead
                                                    ? FontWeight.w600
                                                    : FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                            ),
                                          if (message.isNotEmpty)
                                            Text(
                                              message,
                                              style: const TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 13,
                                                  height: 1.4),
                                            ),
                                          if (!isRead)
                                            const SizedBox(height: 4),
                                          if (!isRead)
                                            const Text(
                                              'Tap to mark as read',
                                              style: TextStyle(
                                                  color: Color(0xff7c3aed),
                                                  fontSize: 11),
                                            ),
                                        ],
                                      ),
                                    ),
                                    // Delete button
                                    IconButton(
                                      icon: const Icon(Icons.close,
                                          color: Colors.black26,
                                          size: 18),
                                      onPressed: () => _delete(id),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 30, minHeight: 30),
                                    ),
                                  ],
                                ),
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