import 'package:flutter/material.dart';

import '../models/employee_models.dart';
import '../state/employee_workflow_controller.dart';
import '../state/employee_workflow_scope.dart';
import '../widgets/workflow_task_card.dart';
import 'workflow_detail_screen.dart';

class ApprovalCenterScreen extends StatelessWidget {
  const ApprovalCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EmployeeWorkflowController controller =
        EmployeeWorkflowScope.of(context);
    final List<WorkflowTask> approvals = controller.pendingApprovals;

    return Scaffold(
      appBar: AppBar(title: const Text('审批中心')),
      body: approvals.isEmpty
          ? const Center(child: Text('当前没有待审批流程'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: approvals.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final WorkflowTask task = approvals[index];
                return WorkflowTaskCard(
                  task: task,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: '驳回',
                        onPressed: controller.isSubmitting
                            ? null
                            : () => controller.reviewTask(task.id, false),
                        icon: const Icon(Icons.close),
                      ),
                      IconButton(
                        tooltip: '通过',
                        onPressed: controller.isSubmitting
                            ? null
                            : () => controller.reviewTask(task.id, true),
                        icon: const Icon(Icons.check),
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => WorkflowDetailScreen(task: task),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
