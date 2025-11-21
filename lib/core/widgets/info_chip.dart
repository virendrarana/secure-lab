import 'package:flutter/material.dart';

class InfoChip extends StatelessWidget {
  final String label;

  const InfoChip(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: const Color(0xFF020617),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF22D3EE),
          fontWeight: FontWeight.w500,
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: const BorderSide(color: Color(0xFF22D3EE), width: 0.6),
      ),
    );
  }
}
