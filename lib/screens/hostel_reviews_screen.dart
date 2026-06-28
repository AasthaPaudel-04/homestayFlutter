import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import 'write_review_screen.dart';

class HostelReviewsScreen extends StatefulWidget {
  final String hostelName;
  final String hostelId; // ← added so we can call the API

  const HostelReviewsScreen({
    super.key,
    required this.hostelName,
    required this.hostelId,
  });

  @override
  State<HostelReviewsScreen> createState() => _HostelReviewsScreenState();
}

class _HostelReviewsScreenState extends State<HostelReviewsScreen> {
  List<dynamic> _reviews = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  // ── GET /api/reviews/hostel/:hostelId ────────────────────────────────────────
  Future<void> _loadReviews() async {
    setState(() => _loading = true);
    try {
      final list = await ReviewService.getHostelReviews(widget.hostelId);
      setState(() => _reviews = list);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load reviews.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double get _avgRating {
    if (_reviews.isEmpty) return 0;
    final sum = _reviews
        .map((r) => ((r['rating'] ?? 0) as num).toDouble())
        .reduce((a, b) => a + b);
    return sum / _reviews.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBrandHeader(
            showBack: true,
            title: 'REVIEWS',
            onBack: () => Navigator.pop(context),
          ),

          // ── Rating header ──────────────────────────────────────────────────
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.hostelName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _loading ? '–' : _avgRating.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return Icon(
                      i < _avgRating.round()
                          ? Icons.star
                          : Icons.star_border,
                      color: Colors.amber,
                      size: 22,
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_reviews.length} review${_reviews.length == 1 ? '' : 's'}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          // ── Review list ────────────────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _reviews.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.rate_review_outlined,
                                size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 14),
                            const Text(
                              'No reviews yet',
                              style: TextStyle(
                                  color: Colors.black38,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Be the first to review',
                              style: TextStyle(color: Colors.black26),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadReviews,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(18),
                          itemCount: _reviews.length,
                          itemBuilder: (context, index) {
                            final r = Map<String, dynamic>.from(
                                _reviews[index] as Map);
                            final user = r['user'] as Map? ?? {};
                            final name = user['name'] ?? 'Anonymous';
                            final rating =
                                ((r['rating'] ?? 0) as num).toInt();
                            final comment = r['comment'] ?? '';
                            final date = (r['createdAt'] ?? '')
                                .toString()
                                .substring(0, 10);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor: const Color(
                                                0xff6c4df6)
                                            .withValues(alpha: 0.1),
                                        child: Text(
                                          name[0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Color(0xff6c4df6),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w700),
                                            ),
                                            Text(
                                              date,
                                              style: const TextStyle(
                                                  color: Colors.black38,
                                                  fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(Icons.star,
                                              color: Colors.amber,
                                              size: 16),
                                          const SizedBox(width: 3),
                                          Text(
                                            rating.toString(),
                                            style: const TextStyle(
                                                fontWeight:
                                                    FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    comment,
                                    style: const TextStyle(
                                        color: Colors.black54,
                                        height: 1.5),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),

          // ── Write review button ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: GradientButton(
              text: 'Write a Review',
              icon: Icons.rate_review,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WriteReviewScreen(
                      hostelName: widget.hostelName,
                      hostelId: widget.hostelId,
                    ),
                  ),
                );
                _loadReviews(); // refresh after returning
              },
            ),
          ),
        ],
      ),
    );
  }
}