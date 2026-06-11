import 'package:flutter/material.dart';
import '../services/app_services.dart';
import '../services/api_service.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/gradient_button.dart';
import '../widgets/modern_textfield.dart';

class WriteReviewScreen extends StatefulWidget {
  final String hostelName;
  final String hostelId; // needed to call the API

  const WriteReviewScreen({
    super.key,
    required this.hostelName,
    required this.hostelId,
  });

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  int _rating = 0;
  bool _submitted = false;
  bool _isLoading = false;
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  // ── Submit to POST /api/reviews ──────────────────────────────────────────────
  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an overall rating')),
      );
      return;
    }
    if (_commentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a review comment')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ReviewService.createReview(
        hostelId: widget.hostelId,
        rating: _rating,
        comment: _commentCtrl.text.trim(),
      );
      setState(() => _submitted = true);
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not submit review.')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppBrandHeader(
              showBack: true,
              title: 'WRITE REVIEW',
              onBack: () => Navigator.pop(context),
            ),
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
                  const Icon(Icons.rate_review,
                      color: Colors.white, size: 54),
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
                  const Text(
                    'Share your experience to help others',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            if (_submitted) _buildSuccessCard() else _buildFormCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessCard() {
    return Container(
      margin: const EdgeInsets.all(22),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 64),
          const SizedBox(height: 18),
          const Text('Review Submitted!',
              style:
                  TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          const Text(
            'Thank you for your honest feedback.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),
          GradientButton(
            text: 'Back',
            icon: Icons.arrow_back,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      margin: const EdgeInsets.all(22),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Overall Rating',
              style:
                  TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _rating = i + 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      i < _rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 40,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Your Review',
              style:
                  TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          ModernTextField(
            label: 'Detailed Review',
            icon: Icons.edit_note,
            maxLines: 5,
            hintText:
                'Tell others about the room quality, food, staff, cleanliness…',
            controller: _commentCtrl,
          ),
          const SizedBox(height: 22),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GradientButton(
                  text: 'Submit Review',
                  icon: Icons.send,
                  onPressed: _submitReview,
                ),
        ],
      ),
    );
  }
}