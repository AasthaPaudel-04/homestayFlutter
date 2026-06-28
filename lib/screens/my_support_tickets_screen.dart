import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import 'support_screen.dart';

class MySupportTicketsScreen extends StatefulWidget {
  const MySupportTicketsScreen({super.key});

  @override
  State<MySupportTicketsScreen> createState() => _MySupportTicketsScreenState();
}

class _MySupportTicketsScreenState extends State<MySupportTicketsScreen> {
  List<dynamic> _tickets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.get('/contact/my');
      setState(() => _tickets = data['contacts'] ?? []);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not load your tickets. Check your network.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'replied': return Colors.green;
      case 'read':    return Colors.blue;
      default:        return Colors.orange;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'replied': return Icons.check_circle_outline;
      case 'read':    return Icons.drafts_outlined;
      default:        return Icons.mail_outlined;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'replied': return 'Replied';
      case 'read':    return 'Read';
      default:        return 'New';
    }
  }

  String _formatDate(String? iso) {
    if (iso == null) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'MY TICKETS',
            onBack: () => Navigator.pop(context),
          ),

          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff6c3df4), Color(0xff9b2ff3), Color(0xffc238e7)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('My Support Tickets',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(
                        '${_tickets.length} ticket${_tickets.length == 1 ? '' : 's'} submitted',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: _loadTickets,
                ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _tickets.isEmpty
                    ? _emptyState()
                    : RefreshIndicator(
                        onRefresh: _loadTickets,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(18),
                          itemCount: _tickets.length,
                          itemBuilder: (context, i) {
                            final t = Map<String, dynamic>.from(_tickets[i]);
                            return _ticketCard(t);
                          },
                        ),
                      ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SupportScreen()),
        ).then((_) => _loadTickets()),
        backgroundColor: const Color(0xff6c3df4),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Ticket',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _ticketCard(Map<String, dynamic> t) {
    final status   = t['status'] as String? ?? 'new';
    final subject  = t['subject'] as String? ?? '';
    final message  = t['message'] as String? ?? '';
    final reply    = t['adminReply'] as String? ?? '';
    final created  = _formatDate(t['createdAt'] as String?);
    final repliedAt = _formatDate(t['repliedAt'] as String?);
    final hasReply = reply.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: hasReply
            ? Border.all(color: Colors.green.withValues(alpha: 0.3), width: 1.5)
            : Border.all(color: Colors.transparent),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_statusIcon(status),
                      color: _statusColor(status), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subject,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text('Submitted $created',
                          style: const TextStyle(
                              color: Colors.black38, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: _statusColor(status).withValues(alpha: 0.35)),
                  ),
                  child: Text(_statusLabel(status),
                      style: TextStyle(
                          color: _statusColor(status),
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          // Your message
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your message',
                      style: TextStyle(
                          color: Colors.black38,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(message,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 13, height: 1.5)),
                ],
              ),
            ),
          ),

          // Admin reply (shown prominently when available)
          if (hasReply) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.support_agent,
                            size: 15, color: Colors.green.shade700),
                        const SizedBox(width: 6),
                        Text(
                          'Support replied${repliedAt.isNotEmpty ? ' · $repliedAt' : ''}',
                          style: TextStyle(
                              color: Colors.green.shade700,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(reply,
                        style: TextStyle(
                            color: Colors.green.shade900,
                            fontSize: 13,
                            height: 1.5)),
                  ],
                ),
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule,
                        size: 15, color: Colors.amber.shade700),
                    const SizedBox(width: 8),
                    Text(
                      status == 'read'
                          ? 'Your ticket has been read — a reply is coming soon.'
                          : 'Waiting for admin to review your ticket.',
                      style: TextStyle(
                          color: Colors.amber.shade800,
                          fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: const Color(0xff6c4df6).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.support_agent,
                  size: 44, color: Color(0xff6c4df6)),
            ),
            const SizedBox(height: 18),
            const Text("No tickets yet",
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            const Text(
              "Submit a support request if you need help — our team will get back to you within 24 hours.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black45, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}