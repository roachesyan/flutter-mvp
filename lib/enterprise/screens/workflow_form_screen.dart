import 'package:flutter/material.dart';

import '../models/employee_models.dart';
import '../state/employee_workflow_controller.dart';
import '../state/employee_workflow_scope.dart';

class WorkflowFormScreen extends StatefulWidget {
  const WorkflowFormScreen({super.key});

  @override
  State<WorkflowFormScreen> createState() => _WorkflowFormScreenState();
}

class _WorkflowFormScreenState extends State<WorkflowFormScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('发起申请'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.flight_takeoff), text: '出差'),
            Tab(icon: Icon(Icons.receipt_long), text: '报销'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _TravelForm(),
          _ReimbursementForm(),
        ],
      ),
    );
  }
}

class _TravelForm extends StatefulWidget {
  const _TravelForm();

  @override
  State<_TravelForm> createState() => _TravelFormState();
}

class _TravelFormState extends State<_TravelForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  DateTime _startDate = DateTime(2026, 6, 24);
  DateTime _endDate = DateTime(2026, 6, 26);

  @override
  void dispose() {
    _destinationController.dispose();
    _reasonController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EmployeeWorkflowController controller =
        EmployeeWorkflowScope.of(context);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _destinationController,
            decoration: const InputDecoration(
              labelText: '出差地点',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _reasonController,
            minLines: 3,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: '出差事由',
              prefixIcon: Icon(Icons.description_outlined),
            ),
            validator: _required,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DatePickerTile(
                  label: '开始日期',
                  date: _startDate,
                  onChanged: (date) {
                    setState(() {
                      _startDate = date;
                      if (_endDate.isBefore(_startDate)) {
                        _endDate = _startDate;
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DatePickerTile(
                  label: '结束日期',
                  date: _endDate,
                  onChanged: (date) {
                    setState(() {
                      _endDate = date;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _budgetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '预计费用',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
            validator: _positiveNumber,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: controller.isSubmitting
                ? null
                : () async {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    final WorkflowTask? task = await controller.submitTravel(
                      TravelApplicationDraft(
                        destination: _destinationController.text.trim(),
                        reason: _reasonController.text.trim(),
                        startDate: _startDate,
                        endDate: _endDate,
                        estimatedBudget: double.parse(
                          _budgetController.text.trim(),
                        ),
                      ),
                    );

                    if (!context.mounted || task == null) {
                      return;
                    }
                    _destinationController.clear();
                    _reasonController.clear();
                    _budgetController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('出差申请已提交：${task.id}')),
                    );
                  },
            icon: controller.isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_outlined),
            label: Text(controller.isSubmitting ? '提交中' : '提交出差申请'),
          ),
        ],
      ),
    );
  }
}

class _ReimbursementForm extends StatefulWidget {
  const _ReimbursementForm();

  @override
  State<_ReimbursementForm> createState() => _ReimbursementFormState();
}

class _ReimbursementFormState extends State<_ReimbursementForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _invoiceCountController =
      TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  String _category = '差旅费';

  @override
  void dispose() {
    _amountController.dispose();
    _invoiceCountController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EmployeeWorkflowController controller =
        EmployeeWorkflowScope.of(context);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(
              labelText: '费用类型',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: const [
              DropdownMenuItem(value: '差旅费', child: Text('差旅费')),
              DropdownMenuItem(value: '业务招待费', child: Text('业务招待费')),
              DropdownMenuItem(value: '办公采购', child: Text('办公采购')),
              DropdownMenuItem(value: '培训费', child: Text('培训费')),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }
              setState(() {
                _category = value;
              });
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '报销金额',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
            validator: _positiveNumber,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _invoiceCountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '发票张数',
              prefixIcon: Icon(Icons.receipt_outlined),
            ),
            validator: _positiveInteger,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _remarkController,
            minLines: 3,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: '费用说明',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
            validator: _required,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: controller.isSubmitting
                ? null
                : () async {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    final WorkflowTask? task =
                        await controller.submitReimbursement(
                      ReimbursementDraft(
                        category: _category,
                        amount: double.parse(_amountController.text.trim()),
                        invoiceCount: int.parse(
                          _invoiceCountController.text.trim(),
                        ),
                        remark: _remarkController.text.trim(),
                      ),
                    );

                    if (!context.mounted || task == null) {
                      return;
                    }
                    _amountController.clear();
                    _invoiceCountController.clear();
                    _remarkController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('报销申请已提交：${task.id}')),
                    );
                  },
            icon: controller.isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_outlined),
            label: Text(controller.isSubmitting ? '提交中' : '提交报销申请'),
          ),
        ],
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.date,
    required this.onChanged,
  });

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2026, 1, 1),
          lastDate: DateTime(2027, 12, 31),
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      icon: const Icon(Icons.calendar_month_outlined),
      label: Text('$label ${date.month}/${date.day}'),
    );
  }
}

String? _required(String? value) {
  if (value == null || value.trim().isEmpty) {
    return '请填写必填项';
  }
  return null;
}

String? _positiveNumber(String? value) {
  final double? number = double.tryParse(value?.trim() ?? '');
  if (number == null || number <= 0) {
    return '请输入大于 0 的数字';
  }
  return null;
}

String? _positiveInteger(String? value) {
  final int? number = int.tryParse(value?.trim() ?? '');
  if (number == null || number <= 0) {
    return '请输入大于 0 的整数';
  }
  return null;
}
