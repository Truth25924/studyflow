import 'package:flutter/material.dart';

class ModernButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  const ModernButton({required this.label, required this.onPressed, this.icon, super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12)),
      icon: icon == null ? const SizedBox() : Icon(icon, size: 18),
      onPressed: onPressed,
      label: Text(label),
    );
  }
}