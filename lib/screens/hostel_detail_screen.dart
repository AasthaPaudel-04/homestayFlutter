import 'package:flutter/material.dart';
import '../services/hostel_service.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import 'booking_form_screen.dart';
import 'write_review_screen.dart';
import 'chat_screen.dart';

class HostelDetailScreen extends StatefulWidget {
  final String hostelId;

  const HostelDetailScreen({
    super.key,
    required this.hostelId,
  });

  @override
  State<HostelDetailScreen> createState() => _HostelDetailScreenState();
}

class _HostelDetailScreenState extends State<HostelDetailScreen> {
  Map<String, dynamic>? _hostel;
  List<dynamic> _reviews = [];

  // Whether the current user has already submitted a review
  bool _userHasReview = false;

  bool _loading       = true;
  bool _startingChat  = false;

  // Image gallery page index
  int _imgPage = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      // Load hostel + reviews in parallel; check user's own review separately
      // (own-review check can fail silently — it's not critical)
      final results = await Future.wait([
        HostelService.getHostel(widget.hostelId),
        ReviewService.getHostelReviews(widget.hostelId),
      ]);

      final hostel  = results[0] as Map<String, dynamic>;
      final reviews = results[1] as List<dynamic>;

      // Check if the logged-in user already has a review
      bool userHasReview = false;
      try {
        final rvData = await ApiService.get('/reviews/my/${widget.hostelId}');
        userHasReview = rvData['review'] != null;
      } catch (_) {
        // Not logged in or network error — show "Write Review" button anyway
      }

      setState(() {
        _hostel        = hostel;
        _reviews       = reviews;
        _userHasReview = userHasReview;
      });
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load hostel details.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Open review screen and refresh on return ─────────────────────────────
  void _openReview() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WriteReviewScreen(
          hostelName: _hostel!['name'] ?? '',
          hostelId: widget.hostelId,
        ),
      ),
    ).then((_) => _loadData()); // refresh so review count / list updates
  }

  // ── Start or continue a chat with this hostel's owner ────────────────────
  Future<void> _messageOwner() async {
    if (_hostel == null) return;
    setState(() => _startingChat = true);
    try {
      final data = await ApiService.post('/chat/conversations', {
        'hostelId': widget.hostelId,
      });

      final conversation =
          (data['conversation'] as Map<String, dynamic>?) ?? {};
      final convId = conversation['_id']?.toString() ?? '';

      if (convId.isEmpty) throw Exception('No conversation ID returned');

      // Derive owner name from participants list
      final participants = conversation['participants'] as List? ?? [];
      String ownerName = 'Owner';
      for (final p in participants) {
        if (p is Map && p['role'] == 'owner') {
          ownerName = p['name'] ?? 'Owner';
          break;
        }
      }

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            conversationId: convId,
            title: _hostel!['name'] ?? 'Hostel Chat',
            otherName: ownerName,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not open chat. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _startingChat = false);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    if (_hostel == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Hostel not found')),
      );
    }

    final hostel    = _hostel!;
    final loc       = hostel['location'] as Map? ?? {};
    final images    = hostel['images'] as List? ?? [];
    final amenities = hostel['amenities'] as List? ?? [];
    final rating    = (hostel['rating'] as num?)?.toStringAsFixed(1) ?? '0.0';
    final numReviews = hostel['numReviews'] ?? 0;
    final available  = (hostel['availableRooms'] as num?)?.toInt() ?? 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Collapsing image header ───────────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: const Color(0xff6c3df4),
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(hostel['name'] ?? '',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800)),
            flexibleSpace: FlexibleSpaceBar(
              background: images.isEmpty
                  ? _imageFallback()
                  : Stack(
                      children: [
                        // Image gallery
                        PageView.builder(
                          itemCount: images.length,
                          onPageChanged: (i) =>
                              setState(() => _imgPage = i),
                          itemBuilder: (_, i) => Image.network(
                            ApiService.imageUrl(images[i] as String),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (_, _, _) =>
                                _imageFallback(),
                          ),
                        ),
                        // Page dots
                        if (images.length > 1)
                          Positioned(
                            bottom: 12,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                images.length,
                                (i) => Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 3),
                                  height: 7,
                                  width: _imgPage == i ? 18 : 7,
                                  decoration: BoxDecoration(
                                    color: _imgPage == i
                                        ? Colors.white
                                        : Colors.white54,
                                    borderRadius:
                                        BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),

          // ── Content ───────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + gender badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          hostel['name'] ?? '',
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xff6c4df6).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          hostel['genderType'] ?? '',
                          style: const TextStyle(
                            color: Color(0xff6c4df6),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Location
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 16, color: Colors.black45),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            loc['address'],
                            loc['city']
                          ].where((v) => v != null && v != '').join(', '),
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Rating + availability row
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text('$rating ($numReviews reviews)',
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 16),
                      Icon(Icons.bed_outlined,
                          size: 16,
                          color: available > 0 ? Colors.green : Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        available > 0
                            ? '$available rooms available'
                            : 'No rooms available',
                        style: TextStyle(
                          fontSize: 14,
                          color: available > 0
                              ? Colors.green.shade700
                              : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Price
                  Text(
                    'Rs. ${hostel['price']} / month',
                    style: const TextStyle(
                      fontSize: 24,
                      color: Color(0xff6c4df6),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Description
                  const Text('Description',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    hostel['description'] ?? '',
                    style: const TextStyle(
                        color: Colors.black54, height: 1.6, fontSize: 14),
                  ),

                  // Amenities
                  if (amenities.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    const Text('Amenities',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: amenities.map((item) {
                        return Chip(
                          label: Text(item.toString(),
                              style: const TextStyle(fontSize: 13)),
                          backgroundColor: Colors.teal.shade50,
                          side: BorderSide(color: Colors.teal.shade200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                        );
                      }).toList(),
                    ),
                  ],

                  // ── Reviews section ──────────────────────────────────────
                  const SizedBox(height: 26),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: Text('Reviews',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      // ── Always-visible review button ──────────────────────
                      TextButton.icon(
                        onPressed: _openReview,
                        icon: Icon(
                          _userHasReview
                              ? Icons.edit_outlined
                              : Icons.rate_review_outlined,
                          size: 16,
                          color: const Color(0xff6c4df6),
                        ),
                        label: Text(
                          _userHasReview ? 'Edit Review' : 'Write a Review',
                          style: const TextStyle(color: Color(0xff6c4df6)),
                        ),
                      ),
                    ],
                  ),

                  if (_reviews.isEmpty)
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.star_border,
                                size: 40, color: Colors.grey.shade300),
                            const SizedBox(height: 8),
                            const Text('No reviews yet. Be the first!',
                                style: TextStyle(
                                    color: Colors.black38, fontSize: 14)),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    const SizedBox(height: 10),
                    ..._reviews.take(5).map((r) {
                      final rev  = Map<String, dynamic>.from(r as Map);
                      final user = rev['user'] as Map? ?? {};
                      final stars =
                          (rev['rating'] as num?)?.toInt() ?? 0;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: const Color(0xff6c4df6)
                                      .withValues(alpha: 0.12),
                                  child: Text(
                                    (user['name'] as String? ?? 'U')
                                        .isNotEmpty
                                        ? (user['name'] as String)[0]
                                            .toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                        color: Color(0xff6c4df6),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    user['name'] ?? 'Anonymous',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Row(
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      i < stars
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.amber,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(rev['comment'] ?? '',
                                style: const TextStyle(
                                    color: Colors.black54,
                                    height: 1.4,
                                    fontSize: 13)),
                          ],
                        ),
                      );
                    }),
                  ],

                  const SizedBox(height: 28),

                  // ── Action buttons ─────────────────────────────────────────
                  // Message Owner
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          _startingChat ? null : _messageOwner,
                      icon: _startingChat
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2),
                            )
                          : const Icon(Icons.chat_bubble_outline,
                              color: Color(0xff6c4df6)),
                      label: Text(
                        _startingChat
                            ? 'Opening chat…'
                            : 'Message Owner',
                        style: const TextStyle(color: Color(0xff6c4df6)),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Color(0xff6c4df6)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Book Now
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: available > 0
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookingFormScreen(
                                      hostel: hostel),
                                ),
                              )
                          : null,
                      icon: const Icon(Icons.book_online),
                      label: Text(
                        available > 0
                            ? 'Book Now'
                            : 'No Rooms Available',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: const Color(0xff6c3df4),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: Colors.teal.shade50,
      child: const Center(
        child: Icon(Icons.apartment, size: 100, color: Colors.teal),
      ),
    );
  }
}