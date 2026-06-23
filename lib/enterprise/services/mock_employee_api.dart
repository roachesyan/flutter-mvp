import '../models/employee_models.dart';

/// 企业员工 App 的 mock 后端。
///
/// 这里模拟了移动端常见接口：工作台、流程列表、提交申请、审批。
/// 面试时可以强调：UI 层没有直接依赖假数据，后续换成真实 HTTP 接口时，
/// 只需要替换 service 或 repository 的实现。
class MockEmployeeApi {
  Future<EmployeeProfile> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 260));
    return const EmployeeProfile(
      name: '秦越',
      department: '生产运营中心',
      position: '移动端开发工程师',
      employeeNo: 'HD-CEM-1024',
      plantName: '华东水泥集团',
    );
  }

  Future<List<DashboardMetric>> fetchMetrics() async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    return const [
      DashboardMetric(title: '待审批', value: '8', subtitle: '含 3 条紧急流程'),
      DashboardMetric(title: '本月出差', value: '5', subtitle: '预计费用 ¥12,800'),
      DashboardMetric(title: '报销中', value: '11', subtitle: '合计 ¥36,420'),
      DashboardMetric(title: '制度公告', value: '4', subtitle: '差旅标准已更新'),
    ];
  }

  Future<List<WorkflowTask>> fetchWorkflowTasks() async {
    await Future<void>.delayed(const Duration(milliseconds: 420));
    return [
      WorkflowTask(
        id: 'TR20260623001',
        type: WorkflowType.travel,
        title: '南京粉磨站设备巡检',
        applicant: '周明',
        department: '设备管理部',
        amount: 3200,
        status: WorkflowStatus.pending,
        createdAt: DateTime(2026, 6, 23, 9, 15),
        currentNode: '部门经理审批',
        description: '前往南京粉磨站排查辊压机振动异常，并完成巡检报告。',
      ),
      WorkflowTask(
        id: 'RB20260622009',
        type: WorkflowType.reimbursement,
        title: '采购业务招待费报销',
        applicant: '刘倩',
        department: '供应链中心',
        amount: 1860,
        status: WorkflowStatus.pending,
        createdAt: DateTime(2026, 6, 22, 16, 40),
        currentNode: '财务复核',
        description: '与石灰石供应商进行合同谈判产生的餐饮与交通费用。',
      ),
      WorkflowTask(
        id: 'TR20260621006',
        type: WorkflowType.travel,
        title: '合肥总部经营分析会',
        applicant: '秦越',
        department: '生产运营中心',
        amount: 2450,
        status: WorkflowStatus.approved,
        createdAt: DateTime(2026, 6, 21, 11, 10),
        currentNode: '流程结束',
        description: '参加二季度经营分析会，汇报移动端流程改造进展。',
      ),
      WorkflowTask(
        id: 'RB20260619002',
        type: WorkflowType.reimbursement,
        title: '移动端测试机采购报销',
        applicant: '秦越',
        department: '信息技术部',
        amount: 5899,
        status: WorkflowStatus.rejected,
        createdAt: DateTime(2026, 6, 19, 14, 20),
        currentNode: '申请人修改',
        description: '发票抬头与采购合同主体不一致，需要补充说明。',
      ),
    ];
  }

  Future<WorkflowTask> submitTravelApplication(
    TravelApplicationDraft draft,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 520));
    return WorkflowTask(
      id: 'TR${DateTime.now().millisecondsSinceEpoch}',
      type: WorkflowType.travel,
      title: '${draft.destination}出差申请',
      applicant: '秦越',
      department: '信息技术部',
      amount: draft.estimatedBudget,
      status: WorkflowStatus.pending,
      createdAt: DateTime.now(),
      currentNode: '直属领导审批',
      description: draft.reason,
    );
  }

  Future<WorkflowTask> submitReimbursement(ReimbursementDraft draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 520));
    return WorkflowTask(
      id: 'RB${DateTime.now().millisecondsSinceEpoch}',
      type: WorkflowType.reimbursement,
      title: '${draft.category}报销',
      applicant: '秦越',
      department: '信息技术部',
      amount: draft.amount,
      status: WorkflowStatus.pending,
      createdAt: DateTime.now(),
      currentNode: '财务初审',
      description: '${draft.invoiceCount} 张发票，备注：${draft.remark}',
    );
  }

  Future<void> approveTask(String taskId, bool approved) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));
  }
}
