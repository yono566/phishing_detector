import 'package:flutter/material.dart';

class FeatureRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isSuspicious;

  const FeatureRow({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.isSuspicious = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSuspicious 
              ? Colors.redAccent.withOpacity(0.3) 
              : Colors.white.withOpacity(0.05),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isSuspicious ? Colors.redAccent : Colors.grey[400],
            size: 20,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[300],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isSuspicious ? Colors.redAccent : Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
