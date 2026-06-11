import 'package:flutter/material.dart';

/// A styled text field.  Accepts an optional [controller] so screens that need
/// to read the input can pass one in.  The original usage with no controller
/// (purely decorative / non-interactive) continues to work unchanged.
class ModernTextField extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool obscureText;
  final int maxLines;
  final String? hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  const ModernTextField({
    super.key,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.maxLines = 1,
    this.hintText,
    this.controller,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: const Color(0xff7c3aed)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xff7c3aed), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}