import 'package:flutter/material.dart';

import '../models/employee_models.dart';

class WorkflowStatusFilter extends StatelessWidget {
  const WorkflowStatusFilter({
    required this.selectedStatus,
    required this.onChanged,
    super.key,
  });

  final WorkflowStatus? selectedStatus;
  final ValueChanged<WorkflowStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final List<WorkflowStatus?> statuses = <WorkflowStatus?>[
      null,
      ...WorkflowStatus.values,
    ];

    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final WorkflowStatus? status = statuses[index];
          return ChoiceChip(
            label: Text(status?.label ?? '全部'),
            selected: selectedStatus == status,
            onSelected: (_) => onChanged(status),
          );
        },
      ),
    );
  }
}
