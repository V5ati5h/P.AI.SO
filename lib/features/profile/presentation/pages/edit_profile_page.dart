import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';

class EditProfilePage extends GetView<ProfileController> {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = controller.settings.value;
    if (s == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final nameCtrl = TextEditingController(text: s.name);
    final incomeCtrl = TextEditingController(text: s.monthlyIncome.toString());
    final budgetCtrl = TextEditingController(text: s.monthlyBudget.toString());
    final _selectedCurrency = s.currency.obs;
    final _salaryDay = s.salaryDay.obs;
    final _formKey = GlobalKey<FormState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Obx(() => DropdownButtonFormField(
              value: _selectedCurrency.value,
              items: ['INR', 'USD', 'EUR', 'GBP', 'JPY'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => _selectedCurrency.value = v!,
              decoration: const InputDecoration(labelText: 'Currency', border: OutlineInputBorder()),
            )),
            const SizedBox(height: 16),
            TextFormField(
              controller: incomeCtrl,
              decoration: const InputDecoration(labelText: 'Monthly Income', border: OutlineInputBorder(), prefixText: '₹ '),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Obx(() => DropdownButtonFormField(
              value: _salaryDay.value,
              items: List.generate(28, (i) => i + 1).map((d) => DropdownMenuItem(value: d, child: Text('$d'))).toList(),
              onChanged: (v) => _salaryDay.value = v!,
              decoration: const InputDecoration(labelText: 'Salary Day', border: OutlineInputBorder()),
            )),
            const SizedBox(height: 16),
            TextFormField(
              controller: budgetCtrl,
              decoration: const InputDecoration(labelText: 'Monthly Budget', border: OutlineInputBorder(), prefixText: '₹ '),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                controller.updateProfile(
                  name: nameCtrl.text,
                  currency: _selectedCurrency.value,
                  monthlyIncome: double.tryParse(incomeCtrl.text) ?? 0,
                  salaryDay: _salaryDay.value,
                  monthlyBudget: double.tryParse(budgetCtrl.text) ?? 0,
                );
                Get.back();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
