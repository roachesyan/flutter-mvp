import 'package:flutter/material.dart';

import '../models/employee_models.dart';
import '../widgets/status_badge.dart';

class WorkflowDetailScreen extends StatelessWidget {
  const WorkflowDetailScreen({required this.task, super.key});

  final WorkflowTask task;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('流程详情')),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    StatusBadge(status: task.status),
                  ],
                ),
                const SizedBox(height: 12),
                _DetailLine(label: '流程编号', value: task.id),
                _DetailLine(label: '流程类型', value: task.type.label),
                _DetailLine(label: '申请人', value: task.applicant),
                _DetailLine(label: '所属部门', value: task.department),
                _DetailLine(
                  label: '申请金额',
                  value: '¥${task.amount.toStringAsFixed(0)}',
                ),
                _DetailLine(label: '当前节点', value: task.currentNode),
                _DetailLine(label: '申请说明', value: task.description),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '审批时间线',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          _TimelineItem(
            title: '提交申请',
            subtitle: '${task.applicant} 已提交流程',
            done: true,
          ),
          _TimelineItem(
            title: task.currentNode,
            subtitle: task.status == WorkflowStatus.pending
                ? '等待处理'
                : task.status.label,
            done: task.status != WorkflowStatus.pending,
          ),
          _TimelineItem(
            title: '流程归档',
            subtitle: task.status == WorkflowStatus.approved ? '已完成' : '未完成',
            done: task.status == WorkflowStatus.approved,
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF68736F)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.subtitle,
    required this.done,
  });

  final String title;
  final String subtitle;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 14,
        backgroundColor:
            done ? const Color(0xFF136F63) : const Color(0xFFD8D1C4),
        child: Icon(
          done ? Icons.check : Icons.more_horiz,
          size: 16,
          color: Colors.white,
        ),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
