import 'package:flutter/material.dart';

class AppBrandHeader extends StatelessWidget {
  final bool showBack;
  final String? title;
  final VoidCallback? onBack;

  const AppBrandHeader({
    super.key,
    this.showBack = false,
    this.title,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (showBack)
              IconButton(
                onPressed: onBack ?? () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
              ),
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
                  "H",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              title ?? "HOMESTAY",
              style: const TextStyle(
                color: Color(0xff6c4df6),
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}