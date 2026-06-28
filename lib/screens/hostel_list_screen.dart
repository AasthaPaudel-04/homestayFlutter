import 'package:flutter/material.dart';
import '../services/hostel_service.dart';
import '../services/api_service.dart';
import '../widgets/hostel_card.dart';
import 'hostel_detail_screen.dart';

/// HostelListScreen — now fetches from GET /api/hostels with search + filters.
class HostelListScreen extends StatefulWidget {
  const HostelListScreen({super.key});

  @override
  State<HostelListScreen> createState() => _HostelListScreenState();
}

class _HostelListScreenState extends State<HostelListScreen> {
  final _searchController = TextEditingController();
  String? _selectedCity;
  String? _selectedGender;

  List<dynamic> _hostels = [];
  int _total = 0;
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;

  final List<String> _cities = [
    'Kathmandu', 'Pokhara', 'Chitwan', 'Lalitpur', 'Bhaktapur',
  ];
  final List<String> _genders = ['male', 'female', 'co-ed'];

  @override
  void initState() {
    super.initState();
    _loadHostels(reset: true);
  }

  Future<void> _loadHostels({bool reset = false}) async {
    if (_loading) return;
    if (reset) {
      _page = 1;
      _hasMore = true;
    }
    if (!_hasMore) return;

    setState(() => _loading = true);
    try {
      final data = await HostelService.getHostels(
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        city: _selectedCity,
        genderType: _selectedGender,
        page: _page,
      );

      final fetched = data['hostels'] as List<dynamic>;
      final totalPages = data['totalPages'] as int;

      setState(() {
        if (reset) {
          _hostels = fetched;
        } else {
          _hostels.addAll(fetched);
        }
        _total = data['total'] as int;
        _hasMore = _page < totalPages;
        _page++;
      });
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Failed to load hostels. Check your network.');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openDetail(Map<String, dynamic> hostel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HostelDetailScreen(hostelId: hostel['_id']),
      ),
    );
  }

  /// Convert a server hostel map into the shape HostelCard expects.
  /// Keeping this adapter here avoids touching the existing widget.
  Map<String, dynamic> _toCardModel(Map<String, dynamic> h) {
    final loc = h['location'] as Map<String, dynamic>? ?? {};
    final images = h['images'] as List<dynamic>? ?? [];
    return {
      'name': h['name'] ?? '',
      'location': '${loc['address'] ?? ''}, ${loc['city'] ?? ''}',
      'price': 'Rs. ${h['price']} / day',
      'beds': '${h['availableRooms']} rooms',
      'gender': h['genderType'] ?? '',
      'rating': (h['rating'] ?? 0).toString(),
      'image': images.isNotEmpty
          ? ApiService.imageUrl(images.first as String)
          : 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=800',
      'description': h['description'] ?? '',
      'facilities': List<String>.from(h['amenities'] ?? []),
      // keep original for detail navigation
      '_id': h['_id'],
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff7f7fb),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff6c4df6), Color(0xffb238e8)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text(
                  'H',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'HOMESTAY',
              style: TextStyle(
                color: Color(0xff6c4df6),
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () => _loadHostels(reset: true),
        child: CustomScrollView(
          slivers: [
            // ── Search bar ──────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Search input
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          const Icon(Icons.search, color: Colors.grey),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              decoration: const InputDecoration(
                                hintText: 'Search by name or location…',
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _loadHostels(reset: true),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () => _loadHostels(reset: true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff4f46e5),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('Search'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Filter chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          // City filter
                          ..._cities.map((city) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(city),
                                  selected: _selectedCity == city,
                                  onSelected: (sel) {
                                    setState(() {
                                      _selectedCity = sel ? city : null;
                                    });
                                    _loadHostels(reset: true);
                                  },
                                  selectedColor: const Color(0xff6c4df6),
                                  labelStyle: TextStyle(
                                    color: _selectedCity == city
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Count header ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                child: Text(
                  '$_total hostel${_total == 1 ? '' : 's'} found',
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            ),

            // ── Hostel list ─────────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == _hostels.length) {
                      // Load more trigger
                      if (_hasMore && !_loading) {
                        _loadHostels();
                      }
                      return _loading
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : const SizedBox.shrink();
                    }
                    final hostel =
                        Map<String, dynamic>.from(_hostels[index] as Map);
                    final card = _toCardModel(hostel);
                    return HostelCard(
                      hostel: card,
                      onTap: () => _openDetail(hostel),
                    );
                  },
                  childCount: _hostels.length + (_hasMore || _loading ? 1 : 0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}