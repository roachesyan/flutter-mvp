import 'package:cement_employee_app/enterprise/models/employee_models.dart';
import 'package:cement_employee_app/enterprise/repositories/employee_repository.dart';
import 'package:cement_employee_app/enterprise/services/mock_employee_api.dart';
import 'package:cement_employee_app/enterprise/state/employee_workflow_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loadDashboard loads profile, metrics and workflow tasks', () async {
    final EmployeeWorkflowController controller = EmployeeWorkflowController(
      EmployeeRepository(MockEmployeeApi()),
    );

    await controller.loadDashboard();

    expect(controller.profile?.name, '秦越');
    expect(controller.metrics, isNotEmpty);
    expect(controller.tasks, isNotEmpty);
  });

  test('submitTravel inserts a new pending task', () async {
    final EmployeeWorkflowController controller = EmployeeWorkflowController(
      EmployeeRepository(MockEmployeeApi()),
    );
    await controller.loadDashboard();
    final int beforeCount = controller.tasks.length;

    final WorkflowTask? task = await controller.submitTravel(
      TravelApplicationDraft(
        destination: '上海总部',
        reason: '移动端流程评审',
        startDate: DateTime(2026, 6, 24),
        endDate: DateTime(2026, 6, 25),
        estimatedBudget: 1800,
      ),
    );

    expect(task?.status, WorkflowStatus.pending);
    expect(controller.tasks.length, beforeCount + 1);
  });
}
