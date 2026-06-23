import 'package:flutter/material.dart';

import '../models/employee_models.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final WorkflowStatus status;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      WorkflowStatus.draft => const Color(0xFF6F7782),
      WorkflowStatus.pending => const Color(0xFFC78F32),
      WorkflowStatus.approved => const Color(0xFF136F63),
      WorkflowStatus.rejected => const Color(0xFFB8463F),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          status.label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
        ),
      ),
    );
  }
}
