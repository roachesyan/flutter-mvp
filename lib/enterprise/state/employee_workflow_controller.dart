import 'package:flutter/foundation.dart';

import '../models/employee_models.dart';
import '../repositories/employee_repository.dart';

class EmployeeWorkflowController extends ChangeNotifier {
  EmployeeWorkflowController(this._repository);

  final EmployeeRepository _repository;

  EmployeeProfile? _profile;
  List<DashboardMetric> _metrics = <DashboardMetric>[];
  List<WorkflowTask> _tasks = <WorkflowTask>[];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  EmployeeProfile? get profile => _profile;
  List<DashboardMetric> get metrics => List.unmodifiable(_metrics);
  List<WorkflowTask> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  List<WorkflowTask> get pendingApprovals {
    return _tasks
        .where(
          (task) =>
              task.status == WorkflowStatus.pending &&
              task.applicant != (_profile?.name ?? ''),
        )
        .toList();
  }

  List<WorkflowTask> get myApplications {
    return _tasks
        .where((task) => task.applicant == (_profile?.name ?? '秦越'))
        .toList();
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      /// Future.wait 可以并发请求多个接口，减少首屏等待时间。
      final results = await Future.wait<Object>([
        _repository.loadProfile(),
        _repository.loadMetrics(),
        _repository.loadWorkflowTasks(),
      ]);
      _profile = results[0] as EmployeeProfile;
      _metrics = results[1] as List<DashboardMetric>;
      _tasks = results[2] as List<WorkflowTask>;
    } catch (_) {
      _errorMessage = '工作台数据加载失败，请稍后重试';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<WorkflowTask?> submitTravel(TravelApplicationDraft draft) async {
    return _submit(() => _repository.createTravelApplication(draft));
  }

  Future<WorkflowTask?> submitReimbursement(ReimbursementDraft draft) async {
    return _submit(() => _repository.createReimbursement(draft));
  }

  Future<void> reviewTask(String taskId, bool approved) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repository.approveTask(taskId, approved);
      _tasks = _tasks.map((task) {
        if (task.id != taskId) {
          return task;
        }
        return task.copyWith(
          status: approved ? WorkflowStatus.approved : WorkflowStatus.rejected,
          currentNode: approved ? '流程结束' : '申请人修改',
        );
      }).toList();
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<WorkflowTask?> _submit(
    Future<WorkflowTask> Function() action,
  ) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final WorkflowTask task = await action();
      _tasks = <WorkflowTask>[task, ..._tasks];
      return task;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
