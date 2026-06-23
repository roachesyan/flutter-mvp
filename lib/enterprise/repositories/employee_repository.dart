import '../models/employee_models.dart';
import '../services/mock_employee_api.dart';

/// Repository 聚合多个后端接口，为状态层提供更稳定的业务方法。
class EmployeeRepository {
  const EmployeeRepository(this._api);

  final MockEmployeeApi _api;

  Future<EmployeeProfile> loadProfile() => _api.fetchProfile();

  Future<List<DashboardMetric>> loadMetrics() => _api.fetchMetrics();

  Future<List<WorkflowTask>> loadWorkflowTasks() => _api.fetchWorkflowTasks();

  Future<WorkflowTask> createTravelApplication(
    TravelApplicationDraft draft,
  ) {
    return _api.submitTravelApplication(draft);
  }

  Future<WorkflowTask> createReimbursement(ReimbursementDraft draft) {
    return _api.submitReimbursement(draft);
  }

  Future<void> approveTask(String taskId, bool approved) {
    return _api.approveTask(taskId, approved);
  }
}
