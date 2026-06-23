import 'package:flutter/material.dart';

import '../state/employee_workflow_controller.dart';
import '../state/employee_workflow_scope.dart';
import '../widgets/enterprise_section_title.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EmployeeWorkflowController controller =
        EmployeeWorkflowScope.of(context);
    final profile = controller.profile;

    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2DBCE)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFF136F63),
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.name ?? '--',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(profile?.employeeNo ?? '--'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const EnterpriseSectionTitle(
            title: '员工信息',
            subtitle: '用于模拟企业移动端个人中心',
          ),
          const SizedBox(height: 10),
          _InfoTile(label: '所属企业', value: profile?.plantName ?? '--'),
          _InfoTile(label: '部门', value: profile?.department ?? '--'),
          _InfoTile(label: '岗位', value: profile?.position ?? '--'),
          _InfoTile(label: '我的申请', value: '${controller.myApplications.length} 条'),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
