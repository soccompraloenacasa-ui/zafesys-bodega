import 'package:flutter/material.dart';
import '../models/order.dart';

class StatusBadge extends StatelessWidget {
  final OrderStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String text;
    IconData icon;

    switch (status) {
      case OrderStatus.pendiente:
        bgColor = const Color(0xFFFEF3C7); // Amber 100
        textColor = const Color(0xFFD97706); // Amber 600
        text = 'Pendiente';
        icon = Icons.pending_outlined;
        break;
      case OrderStatus.preparado:
        bgColor = const Color(0xFFD1FAE5); // Green 100
        textColor = const Color(0xFF059669); // Green 600
        text = 'Preparado';
        icon = Icons.check_circle_outline;
        break;
      case OrderStatus.entregado:
        bgColor = const Color(0xFFDBEAFE); // Blue 100
        textColor = const Color(0xFF2563EB); // Blue 600
        text = 'Entregado';
        icon = Icons.local_shipping_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
