import 'package:flutter/widgets.dart';

import 'employee_workflow_controller.dart';

class EmployeeWorkflowScope
    extends InheritedNotifier<EmployeeWorkflowController> {
  const EmployeeWorkflowScope({
    required EmployeeWorkflowController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static EmployeeWorkflowController of(BuildContext context) {
    final EmployeeWorkflowScope? scope =
        context.dependOnInheritedWidgetOfExactType<EmployeeWorkflowScope>();
    assert(scope != null, 'EmployeeWorkflowScope 未挂载到 Widget 树上');
    return scope!.notifier!;
  }
}
