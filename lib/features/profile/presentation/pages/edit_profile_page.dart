import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';

class EditProfilePage extends GetView<ProfileController> {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = controller.settings.value;
    final cs = Theme.of(context).colorScheme;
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Personal Info', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    Obx(() => DropdownButtonFormField(
                      value: _selectedCurrency.value,
                      items: ['INR', 'USD', 'EUR', 'GBP', 'JPY'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => _selectedCurrency.value = v!,
                      decoration: const InputDecoration(labelText: 'Currency'),
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Financial Details', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: incomeCtrl,
                      decoration: const InputDecoration(labelText: 'Monthly Income', prefixText: '₹ '),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    Obx(() => DropdownButtonFormField(
                      value: _salaryDay.value,
                      items: List.generate(28, (i) => i + 1).map((d) => DropdownMenuItem(value: d, child: Text('$d'))).toList(),
                      onChanged: (v) => _salaryDay.value = v!,
                      decoration: const InputDecoration(labelText: 'Salary Day'),
                    )),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: budgetCtrl,
                      decoration: const InputDecoration(labelText: 'Monthly Budget', prefixText: '₹ '),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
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
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
