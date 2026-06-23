enum WorkflowType {
  travel('出差申请'),
  reimbursement('报销申请'),
  approval('待我审批');

  const WorkflowType(this.label);

  final String label;
}

enum WorkflowStatus {
  draft('草稿'),
  pending('审批中'),
  approved('已通过'),
  rejected('已驳回');

  const WorkflowStatus(this.label);

  final String label;
}

class EmployeeProfile {
  const EmployeeProfile({
    required this.name,
    required this.department,
    required this.position,
    required this.employeeNo,
    required this.plantName,
  });

  final String name;
  final String department;
  final String position;
  final String employeeNo;
  final String plantName;
}

class DashboardMetric {
  const DashboardMetric({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;
}

class WorkflowTask {
  const WorkflowTask({
    required this.id,
    required this.type,
    required this.title,
    required this.applicant,
    required this.department,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.currentNode,
    required this.description,
  });

  final String id;
  final WorkflowType type;
  final String title;
  final String applicant;
  final String department;
  final double amount;
  final WorkflowStatus status;
  final DateTime createdAt;
  final String currentNode;
  final String description;

  WorkflowTask copyWith({
    WorkflowStatus? status,
    String? currentNode,
  }) {
    return WorkflowTask(
      id: id,
      type: type,
      title: title,
      applicant: applicant,
      department: department,
      amount: amount,
      status: status ?? this.status,
      createdAt: createdAt,
      currentNode: currentNode ?? this.currentNode,
      description: description,
    );
  }
}

class TravelApplicationDraft {
  const TravelApplicationDraft({
    required this.destination,
    required this.reason,
    required this.startDate,
    required this.endDate,
    required this.estimatedBudget,
  });

  final String destination;
  final String reason;
  final DateTime startDate;
  final DateTime endDate;
  final double estimatedBudget;
}

class ReimbursementDraft {
  const ReimbursementDraft({
    required this.category,
    required this.amount,
    required this.invoiceCount,
    required this.remark,
  });

  final String category;
  final double amount;
  final int invoiceCount;
  final String remark;
}
