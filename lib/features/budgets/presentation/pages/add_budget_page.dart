import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/constants/app_constants.dart';
import 'package:pai_so/core/models/budget_model.dart';
import 'package:pai_so/features/budgets/presentation/controllers/budget_controller.dart';

class AddBudgetPage extends StatefulWidget {
  const AddBudgetPage({super.key});

  @override
  State<AddBudgetPage> createState() => _AddBudgetPageState();
}

class _AddBudgetPageState extends State<AddBudgetPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _limitCtrl = TextEditingController();
  final _c = Get.find<BudgetController>();

  String _category = 'overall';
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    _c.addBudget(BudgetModel(
      name: _nameCtrl.text.trim(),
      category: _category,
      limit: double.parse(_limitCtrl.text.trim()),
      month: _month,
      year: _year,
    ));
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Budget')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Budget Name'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem(value: 'overall', child: Text('Overall')),
                  ...AppConstants.categories.map((c) => DropdownMenuItem(value: c.toLowerCase(), child: Text(c))),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _limitCtrl,
                decoration: const InputDecoration(labelText: 'Limit (₹)', prefixText: '₹ '),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (double.tryParse(v.trim()) == null || double.parse(v.trim()) <= 0) return 'Enter a valid amount';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child:               DropdownButtonFormField<int>(
                      initialValue: _month,
                      decoration: const InputDecoration(labelText: 'Month'),
                      items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(DateTime(0, i + 1).monthName()))),
                      onChanged: (v) => setState(() => _month = v!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      initialValue: _year.toString(),
                      decoration: const InputDecoration(labelText: 'Year'),
                      keyboardType: TextInputType.number,
                      onChanged: (v) => _year = int.tryParse(v) ?? _year,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _save, child: const Text('Save Budget')),
            ],
          ),
        ),
      ),
    );
  }
}

extension on DateTime {
  String monthName() {
    const names = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return names[month - 1];
  }
}
