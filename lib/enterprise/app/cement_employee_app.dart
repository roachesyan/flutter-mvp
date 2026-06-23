import 'package:flutter/material.dart';

import '../repositories/employee_repository.dart';
import '../screens/employee_shell.dart';
import '../services/mock_employee_api.dart';
import '../state/employee_workflow_controller.dart';
import '../state/employee_workflow_scope.dart';

class CementEmployeeApp extends StatefulWidget {
  const CementEmployeeApp({super.key});

  @override
  State<CementEmployeeApp> createState() => _CementEmployeeAppState();
}

class _CementEmployeeAppState extends State<CementEmployeeApp> {
  final EmployeeRepository _repository = EmployeeRepository(
    MockEmployeeApi(),
  );
  late final EmployeeWorkflowController _controller =
      EmployeeWorkflowController(_repository)..loadDashboard();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EmployeeWorkflowScope(
      controller: _controller,
      child: MaterialApp(
        title: '华东水泥员工通',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF136F63),
            primary: const Color(0xFF136F63),
            secondary: const Color(0xFFC78F32),
            surface: const Color(0xFFF7F4EE),
          ),
          scaffoldBackgroundColor: const Color(0xFFF7F4EE),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
            backgroundColor: Color(0xFFF7F4EE),
            foregroundColor: Color(0xFF17211F),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD8D1C4)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD8D1C4)),
            ),
          ),
          useMaterial3: true,
        ),
        home: const EmployeeShell(),
      ),
    );
  }
}
