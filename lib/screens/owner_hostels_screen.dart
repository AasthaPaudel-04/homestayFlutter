import 'package:flutter/material.dart';
import '../services/hostel_service.dart';
import '../services/api_service.dart';

class OwnerHostelsScreen extends StatefulWidget {
  const OwnerHostelsScreen({super.key});

  @override
  State<OwnerHostelsScreen> createState() => _OwnerHostelsScreenState();
}

class _OwnerHostelsScreenState extends State<OwnerHostelsScreen> {
  List<dynamic> _hostels = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHostels();
  }

  // ── GET /api/hostels/my-hostels ──────────────────────────────────────────────
  Future<void> _loadHostels() async {
    setState(() => _loading = true);
    try {
      final list = await HostelService.getMyHostels();
      setState(() => _hostels = list);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load your hostels.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── DELETE /api/hostels/:id ──────────────────────────────────────────────────
  Future<void> _deleteHostel(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Hostel'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child:
                const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await HostelService.deleteHostel(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hostel deleted')),
        );
      }
      _loadHostels();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  String _verificationLabel(Map hostel) {
    final status = hostel['verificationStatus'] ?? 'pending';
    switch (status) {
      case 'verified':
        return 'Verified';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Pending';
    }
  }

  Color _verificationColor(Map hostel) {
    final status = hostel['verificationStatus'] ?? 'pending';
    switch (status) {
      case 'verified':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Hostels'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHostels,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _hostels.isEmpty
              ? const Center(
                  child: Text(
                    'No hostels yet.\nTap "Add Hostel" to create your first listing.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black45),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadHostels,
                  child: ListView.builder(
                    itemCount: _hostels.length,
                    itemBuilder: (context, index) {
                      final hostel =
                          Map<String, dynamic>.from(_hostels[index] as Map);
                      final loc = hostel['location'] as Map? ?? {};
                      final name = hostel['name'] ?? '';
                      final city = loc['city'] ?? '';
                      final price = hostel['price'] ?? 0;
                      final available = hostel['availableRooms'] ?? 0;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xff6c4df6),
                                  Color(0xffb238e8)
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.home_work,
                                color: Colors.white),
                          ),
                          title: Text(
                            name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '$city\nRs. $price / month · $available rooms available',
                          ),
                          isThreeLine: true,
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _verificationLabel(hostel),
                                style: TextStyle(
                                  color: _verificationColor(hostel),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () =>
                                    _deleteHostel(hostel['_id'], name),
                                child: const Icon(Icons.delete_outline,
                                    color: Colors.red, size: 20),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}