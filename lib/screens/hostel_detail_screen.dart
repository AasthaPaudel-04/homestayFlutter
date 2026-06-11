import 'package:flutter/material.dart';
import '../services/hostel_service.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import 'booking_form_screen.dart';
import 'write_review_screen.dart';

class HostelDetailScreen extends StatefulWidget {
  // Now takes a hostelId and loads the full data from the API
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
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ── Fetch hostel + reviews in parallel ──────────────────────────────────────
  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        HostelService.getHostel(widget.hostelId),
        ReviewService.getHostelReviews(widget.hostelId),
      ]);
      setState(() {
        _hostel = results[0] as Map<String, dynamic>;
        _reviews = results[1] as List<dynamic>;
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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_hostel == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Hostel not found')),
      );
    }

    final hostel = _hostel!;
    final loc = hostel['location'] as Map? ?? {};
    final images = hostel['images'] as List? ?? [];
    final amenities = hostel['amenities'] as List? ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(hostel['name'] ?? '')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero image ───────────────────────────────────────────────────
            SizedBox(
              height: 210,
              width: double.infinity,
              child: images.isNotEmpty
                  ? Image.network(
                      ApiService.imageUrl(images.first as String),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.teal.shade100,
                        child: const Icon(Icons.apartment,
                            size: 100, color: Colors.teal),
                      ),
                    )
                  : Container(
                      color: Colors.teal.shade100,
                      child: const Icon(Icons.apartment,
                          size: 100, color: Colors.teal),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hostel['name'] ?? '',
                    style: const TextStyle(
                        fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 18),
                      const SizedBox(width: 4),
                      Text(
                          '${loc['address'] ?? ''}, ${loc['city'] ?? ''}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: Colors.orange, size: 18),
                      const SizedBox(width: 4),
                      Text('${hostel['rating'] ?? 0} '
                          '(${hostel['numReviews'] ?? 0} reviews)'),
                      const SizedBox(width: 16),
                      const Icon(Icons.person_outline, size: 18),
                      const SizedBox(width: 4),
                      Text(hostel['genderType'] ?? ''),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Rs. ${hostel['price']} / month',
                    style: const TextStyle(
                      fontSize: 19,
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                      '${hostel['availableRooms'] ?? 0} rooms available'),
                  const SizedBox(height: 20),

                  const Text('Description',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(hostel['description'] ?? ''),

                  const SizedBox(height: 20),
                  const Text('Amenities',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: amenities.map((item) {
                      return Chip(
                        label: Text(item.toString()),
                        backgroundColor: Colors.teal.shade50,
                      );
                    }).toList(),
                  ),

                  // ── Reviews section ────────────────────────────────────────
                  if (_reviews.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text('Recent Reviews',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ..._reviews.take(3).map((r) {
                      final rev = Map<String, dynamic>.from(r as Map);
                      final user = rev['user'] as Map? ?? {};
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  user['name'] ?? 'Anonymous',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const Spacer(),
                                Row(
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      i < (rev['rating'] ?? 0)
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: Colors.amber,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(rev['comment'] ?? '',
                                style: const TextStyle(
                                    color: Colors.black54)),
                          ],
                        ),
                      );
                    }),
                  ],

                  const SizedBox(height: 28),

                  // ── Action buttons ─────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WriteReviewScreen(
                                  hostelName: hostel['name'] ?? '',
                                  hostelId: hostel['_id'] ?? '',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.rate_review_outlined,
                              color: Color(0xff6c4df6)),
                          label: const Text('Reviews',
                              style:
                                  TextStyle(color: Color(0xff6c4df6))),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(14),
                            side: const BorderSide(
                                color: Color(0xff6c4df6)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingFormScreen(
                                  hostel: hostel,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(14),
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Book Now'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}