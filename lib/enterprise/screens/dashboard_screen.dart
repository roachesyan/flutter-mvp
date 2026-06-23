import 'package:flutter/material.dart';

import '../models/employee_models.dart';
import '../state/employee_workflow_controller.dart';
import '../state/employee_workflow_scope.dart';
import '../widgets/enterprise_section_title.dart';
import '../widgets/metric_card.dart';
import '../widgets/workflow_task_card.dart';
import 'workflow_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EmployeeWorkflowController controller =
        EmployeeWorkflowScope.of(context);

    if (controller.isLoading && controller.profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (controller.errorMessage != null && controller.profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('员工工作台')),
        body: Center(
          child: FilledButton.icon(
            onPressed: controller.loadDashboard,
            icon: const Icon(Icons.refresh),
            label: Text(controller.errorMessage!),
          ),
        ),
      );
    }

    final EmployeeProfile? profile = controller.profile;
    final List<WorkflowTask> latestTasks = controller.tasks.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('员工工作台'),
        actions: [
          IconButton(
            tooltip: '刷新',
            onPressed: controller.loadDashboard,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadDashboard,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _ProfileHeader(profile: profile),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.metrics.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
              ),
              itemBuilder: (context, index) {
                return MetricCard(metric: controller.metrics[index]);
              },
            ),
            const SizedBox(height: 22),
            const EnterpriseSectionTitle(
              title: '快捷入口',
              subtitle: '覆盖移动办公高频场景',
            ),
            const SizedBox(height: 10),
            const _QuickActions(),
            const SizedBox(height: 22),
            const EnterpriseSectionTitle(
              title: '最近流程',
              subtitle: '出差、报销、审批状态一屏可查',
            ),
            const SizedBox(height: 10),
            ...latestTasks.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: WorkflowTaskCard(
                  task: task,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => WorkflowDetailScreen(task: task),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final EmployeeProfile? profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F0EB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCADCD4)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFF136F63),
            child: Text(
              profile?.name.substring(0, 1) ?? '员',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${profile?.plantName ?? '华东水泥集团'} · 移动办公',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${profile?.name ?? '--'} / ${profile?.department ?? '--'} / ${profile?.position ?? '--'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF54645F),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.flight_takeoff,
            title: '出差申请',
            subtitle: '差旅预算与行程',
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.receipt_long,
            title: '报销申请',
            subtitle: '发票与费用明细',
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2DBCE)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF136F63)),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
