import 'package:flutter/material.dart';
import '../widgets/app_brand_header.dart';
import 'hostel_detail_screen.dart';

// Wishlist is kept in local state (no backend endpoint for it).
// The only fix here is navigating to HostelDetailScreen with hostelId
// instead of the old hostel map.

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  // Each saved item stores { id, name, location, price, gender, rating }
  // so we can display the card without an extra API call.
  final List<Map<String, dynamic>> _saved = [];

  void _remove(String id) {
    setState(() => _saved.removeWhere((h) => h['_id'] == id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Removed from wishlist')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'WISHLIST',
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Wishlist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_saved.length} saved hostel${_saved.length != 1 ? 's' : ''}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          Expanded(
            child: _saved.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_outline,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 14),
                        const Text(
                          'No saved hostels yet',
                          style: TextStyle(
                              color: Colors.black38,
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap the heart icon on any hostel to save it',
                          style: TextStyle(color: Colors.black26),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(18),
                    itemCount: _saved.length,
                    itemBuilder: (context, i) {
                      final hostel = _saved[i];
                      return _WishlistCard(
                        hostel: hostel,
                        onRemove: () => _remove(hostel['_id']),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HostelDetailScreen(
                                // ← uses hostelId, not hostel map
                                hostelId: hostel['_id'],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _WishlistCard extends StatelessWidget {
  final Map<String, dynamic> hostel;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const _WishlistCard({
    required this.hostel,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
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
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(22)),
              child: Container(
                height: 100,
                width: 90,
                color: Colors.teal.shade50,
                child: const Icon(Icons.apartment,
                    size: 44, color: Colors.teal),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hostel['name'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 13, color: Colors.black38),
                        const SizedBox(width: 3),
                        Text(
                          hostel['location'] ?? '',
                          style: const TextStyle(
                              color: Colors.black45, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hostel['price'] ?? '',
                      style: const TextStyle(
                        color: Color(0xff6c4df6),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star,
                            color: Colors.amber, size: 13),
                        const SizedBox(width: 3),
                        Text(
                          hostel['rating']?.toString() ?? '0',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            hostel['gender'] ?? '',
                            style: const TextStyle(
                                fontSize: 10, color: Colors.teal),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}