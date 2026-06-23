import 'package:flutter/material.dart';

import '../models/employee_models.dart';
import '../state/employee_workflow_controller.dart';
import '../state/employee_workflow_scope.dart';
import '../widgets/workflow_status_filter.dart';
import '../widgets/workflow_task_card.dart';
import 'workflow_detail_screen.dart';

class WorkflowListScreen extends StatefulWidget {
  const WorkflowListScreen({super.key});

  @override
  State<WorkflowListScreen> createState() => _WorkflowListScreenState();
}

class _WorkflowListScreenState extends State<WorkflowListScreen> {
  WorkflowStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final EmployeeWorkflowController controller =
        EmployeeWorkflowScope.of(context);
    final List<WorkflowTask> tasks = controller.tasks.where((task) {
      return _selectedStatus == null || task.status == _selectedStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('流程中心')),
      body: Column(
        children: [
          WorkflowStatusFilter(
            selectedStatus: _selectedStatus,
            onChanged: (status) {
              setState(() {
                _selectedStatus = status;
              });
            },
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final WorkflowTask task = tasks[index];
                return WorkflowTaskCard(
                  task: task,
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
          ),
        ],
      ),
    );
  }
}
