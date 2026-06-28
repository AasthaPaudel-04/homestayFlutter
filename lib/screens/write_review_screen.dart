import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';

class WriteReviewScreen extends StatefulWidget {
  final String hostelName;
  final String hostelId;

  const WriteReviewScreen({
    super.key,
    required this.hostelName,
    required this.hostelId,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  // Existing review (null = user has never reviewed this hostel)
  Map<String, dynamic>? _existingReview;

  int _rating = 0;
  final _commentCtrl = TextEditingController();

  bool _loadingExisting = true; // fetching whether user already reviewed
  bool _isSubmitting    = false;
  bool _isDeleting      = false;
  bool _done            = false; // show success card after submit/delete

  String _doneMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchMyReview();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  // ── Fetch current user's existing review for this hostel ─────────────────
  Future<void> _fetchMyReview() async {
    setState(() => _loadingExisting = true);
    try {
      final data = await ApiService.get('/reviews/my/${widget.hostelId}');
      final review = data['review'] as Map<String, dynamic>?;
      setState(() {
        _existingReview = review;
        if (review != null) {
          // Pre-fill the form with the existing review
          _rating = (review['rating'] as num?)?.toInt() ?? 0;
          _commentCtrl.text = review['comment'] ?? '';
        }
      });
    } catch (_) {
      // Network error — treat as no existing review; user can still create
    } finally {
      if (mounted) setState(() => _loadingExisting = false);
    }
  }

  bool get _isEditMode => _existingReview != null;

  // ── Submit (create or update) ─────────────────────────────────────────────
  Future<void> _submit() async {
    if (_rating == 0) {
      _snack('Please select a star rating');
      return;
    }
    if (_commentCtrl.text.trim().isEmpty) {
      _snack('Please write a comment');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      if (_isEditMode) {
        await ReviewService.updateReview(
          _existingReview!['_id'],
          rating: _rating,
          comment: _commentCtrl.text.trim(),
        );
        setState(() {
          _done = true;
          _doneMessage = 'Your review has been updated.';
        });
      } else {
        await ReviewService.createReview(
          hostelId: widget.hostelId,
          rating: _rating,
          comment: _commentCtrl.text.trim(),
        );
        setState(() {
          _done = true;
          _doneMessage = 'Your review has been submitted. Thank you!';
        });
      }
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not save review. Check your network.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Delete existing review ────────────────────────────────────────────────
  Future<void> _deleteReview() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Review'),
        content: const Text('Are you sure you want to delete your review?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await ReviewService.deleteReview(_existingReview!['_id']);
      setState(() {
        _done = true;
        _doneMessage = 'Your review has been deleted.';
      });
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Could not delete review. Check your network.');
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBrandHeader(
              showBack: true,
              title: _isEditMode ? 'EDIT REVIEW' : 'WRITE REVIEW',
              onBack: () => Navigator.pop(context),
            ),

            // Hero banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 34, 22, 42),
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
                children: [
                  Icon(
                    _isEditMode ? Icons.edit : Icons.rate_review,
                    color: Colors.white,
                    size: 54,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.hostelName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isEditMode
                        ? 'Update your existing review'
                        : 'Share your experience to help others',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Body
            if (_loadingExisting)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_done)
              _buildDoneCard()
            else
              _buildFormCard(),
          ],
        ),
      ),
    );
  }

  // ── Success / done card ───────────────────────────────────────────────────
  Widget _buildDoneCard() {
    return Container(
      margin: const EdgeInsets.all(22),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle_outline,
                color: Colors.green.shade600, size: 48),
          ),
          const SizedBox(height: 18),
          const Text('Done!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(
            _doneMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, height: 1.5),
          ),
          const SizedBox(height: 24),
          GradientButton(
            text: 'Back to Hostel',
            icon: Icons.arrow_back,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // ── Review form ───────────────────────────────────────────────────────────
  Widget _buildFormCard() {
    return Container(
      margin: const EdgeInsets.all(22),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Edit mode notice
          if (_isEditMode) ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xff6c4df6).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xff6c4df6).withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_note,
                      color: Color(0xff6c4df6), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'You already reviewed this hostel',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xff6c4df6),
                              fontSize: 13),
                        ),
                        Text(
                          'Submitted ${_formatDate(_existingReview!['createdAt'])}',
                          style: const TextStyle(
                              color: Colors.black38, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Star rating
          const Text('Your Rating',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _rating = i + 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: Icon(
                        i < _rating ? Icons.star : Icons.star_border,
                        key: ValueKey('$i-${i < _rating}'),
                        color: Colors.amber,
                        size: 42,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          if (_rating > 0) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                _ratingLabel(_rating),
                style: TextStyle(
                  color: _ratingColor(_rating),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Comment
          const Text('Your Review',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          ModernTextField(
            label: 'Detailed Comment',
            icon: Icons.edit_note,
            maxLines: 5,
            hintText:
                'Tell others about room quality, cleanliness, staff, food…',
            controller: _commentCtrl,
          ),
          const SizedBox(height: 24),

          // Submit / Update button
          _isSubmitting
              ? const Center(child: CircularProgressIndicator())
              : GradientButton(
                  text: _isEditMode ? 'Update Review' : 'Submit Review',
                  icon: _isEditMode ? Icons.save : Icons.send,
                  onPressed: _submit,
                ),

          // Delete button (edit mode only)
          if (_isEditMode) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _isDeleting
                  ? const Center(child: CircularProgressIndicator())
                  : OutlinedButton.icon(
                      onPressed: _deleteReview,
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.red, size: 18),
                      label: const Text('Delete my review',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  String _ratingLabel(int r) {
    switch (r) {
      case 1: return 'Poor';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Very Good';
      case 5: return 'Excellent!';
      default: return '';
    }
  }

  Color _ratingColor(int r) {
    if (r <= 2) return Colors.red.shade400;
    if (r == 3) return Colors.orange;
    return Colors.green.shade600;
  }

  String _formatDate(dynamic iso) {
    if (iso == null) return '';
    try {
      final dt = DateTime.parse(iso.toString()).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '';
    }
  }
}