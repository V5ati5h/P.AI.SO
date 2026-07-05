import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pai_so/core/constants/app_constants.dart';
import 'package:pai_so/core/models/transaction_model.dart';
import 'package:pai_so/features/transactions/presentation/controllers/transaction_controller.dart';

class AddTransactionPage extends StatefulWidget {
  final TransactionModel? transaction;

  const AddTransactionPage({super.key, this.transaction});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _merchantCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();

  static const _categoryIcons = {
    'Food': Icons.restaurant,
    'Grocery': Icons.shopping_cart,
    'Rent': Icons.home,
    'Transport': Icons.directions_bus,
    'Shopping': Icons.shopping_bag,
    'Entertainment': Icons.movie,
    'Healthcare': Icons.medical_services,
    'Utilities': Icons.flash_on,
    'Travel': Icons.flight,
    'Education': Icons.school,
    'Investment': Icons.trending_up,
    'Salary': Icons.account_balance,
    'Miscellaneous': Icons.category,
  };

  static const _categoryColors = {
    'Food': Color(0xFFE53935),
    'Grocery': Color(0xFF8E24AA),
    'Rent': Color(0xFF1E88E5),
    'Transport': Color(0xFF43A047),
    'Shopping': Color(0xFFFB8C00),
    'Entertainment': Color(0xFF00ACC1),
    'Healthcare': Color(0xFFD81B60),
    'Utilities': Color(0xFF6D4C41),
    'Travel': Color(0xFF3949AB),
    'Education': Color(0xFF00897B),
    'Investment': Color(0xFF7CB342),
    'Salary': Color(0xFF2E7D32),
    'Miscellaneous': Color(0xFF757575),
  };

  String _category = AppConstants.categories.first;
  String _type = AppConstants.transactionTypes.first;
  String _paymentMethod = AppConstants.paymentMethods.first;
  DateTime _date = DateTime.now();

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final t = widget.transaction!;
      _amountCtrl.text = t.amount.toString();
      _merchantCtrl.text = t.merchant ?? '';
      _notesCtrl.text = t.notes ?? '';
      _tagsCtrl.text = t.tags ?? '';
      _category = t.category;
      _type = t.type;
      _paymentMethod = t.paymentMethod ?? AppConstants.paymentMethods.first;
      _date = t.date;
    }
    _dateCtrl.text = '${_date.day}/${_date.month}/${_date.year}';
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _merchantCtrl.dispose();
    _notesCtrl.dispose();
    _tagsCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.receipt_long_outlined, size: 18, color: cs.onPrimaryContainer),
                        ),
                        const SizedBox(width: 10),
                        Text('Transaction Details', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: cs.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: Icon(Icons.currency_rupee_rounded),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter amount';
                        if (double.tryParse(v) == null) return 'Invalid amount';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryDropdown(cs),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Date',
                        prefixIcon: const Icon(Icons.calendar_today_rounded),
                        suffixIcon: Icon(Icons.arrow_drop_down_rounded, color: cs.primary),
                      ),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 16),
                    _buildTypeDropdown(cs),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: cs.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.info_outline_rounded, size: 18, color: cs.onSecondaryContainer),
                        ),
                        const SizedBox(width: 10),
                        Text('Additional Info', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: cs.onSurfaceVariant)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _merchantCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Merchant',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _paymentMethod,
                      decoration: const InputDecoration(
                        labelText: 'Payment Method',
                        prefixIcon: Icon(Icons.payment_rounded),
                      ),
                      items: AppConstants.paymentMethods
                          .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (v) => setState(() => _paymentMethod = v!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _tagsCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tags',
                        hintText: 'Comma separated',
                        prefixIcon: Icon(Icons.local_offer_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_circle_rounded),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              label: Text(_isEditing ? 'Update Transaction' : 'Save Transaction'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(ColorScheme cs) {
    final cats = Get.find<TransactionController>().allCategories;
    return DropdownButtonFormField<String>(
      value: _category,
      decoration: const InputDecoration(
        labelText: 'Category',
      ),
      isExpanded: true,
      items: [
        ...cats.map((c) => DropdownMenuItem(
              value: c,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: (_categoryColors[c] ?? Colors.grey).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(_categoryIcons[c] ?? Icons.category,
                        size: 16, color: _categoryColors[c] ?? Colors.grey),
                  ),
                  const SizedBox(width: 10),
                  Text(c, style: const TextStyle(fontSize: 14)),
                ],
              ),
            )),
        const DropdownMenuItem(
          value: '__add_custom__',
          child: Row(
            children: [
              Icon(Icons.add_rounded, size: 18),
              SizedBox(width: 10),
              Text('Add Custom', style: TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
      onChanged: (v) {
        if (v == '__add_custom__') {
          _addCustomCategory();
        } else {
          setState(() => _category = v!);
        }
      },
    );
  }

  Widget _buildTypeDropdown(ColorScheme cs) {
    const _typeIcons = {
      'debit': Icons.arrow_upward,
      'credit': Icons.arrow_downward,
      'salary': Icons.account_balance,
      'refund': Icons.replay,
      'investment': Icons.trending_up,
      'emi': Icons.calendar_month,
    };
    const _typeColors = {
      'debit': Color(0xFFE53935),
      'credit': Color(0xFF43A047),
      'salary': Color(0xFF2E7D32),
      'refund': Color(0xFFFB8C00),
      'investment': Color(0xFF7CB342),
      'emi': Color(0xFF6D4C41),
    };
    final types = Get.find<TransactionController>().allTransactionTypes;
    return DropdownButtonFormField<String>(
      value: _type,
      decoration: const InputDecoration(
        labelText: 'Type',
      ),
      isExpanded: true,
      items: [
        ...types.map((t) => DropdownMenuItem(
              value: t,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: (_typeColors[t] ?? Colors.grey).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(_typeIcons[t] ?? Icons.swap_horiz,
                        size: 16, color: _typeColors[t] ?? Colors.grey),
                  ),
                  const SizedBox(width: 10),
                  Text(t, style: const TextStyle(fontSize: 14)),
                ],
              ),
            )),
        const DropdownMenuItem(
          value: '__add_custom_type__',
          child: Row(
            children: [
              Icon(Icons.add_rounded, size: 18),
              SizedBox(width: 10),
              Text('Add Custom', style: TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ],
      onChanged: (v) {
        if (v == '__add_custom_type__') {
          _addCustomType();
        } else {
          setState(() => _type = v!);
        }
      },
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateCtrl.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  Future<void> _addCustomCategory() async {
    final ctrl = TextEditingController();
    final name = await Get.defaultDialog<String>(
      title: 'Add Category',
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Category name', hintText: 'e.g. Subscriptions'),
      ),
      textConfirm: 'Add',
      textCancel: 'Cancel',
      onConfirm: () => Get.back(result: ctrl.text.trim()),
    );
    if (name != null && name.isNotEmpty) {
      await Get.find<TransactionController>().addCustomCategory(name);
      setState(() => _category = name);
    }
    ctrl.dispose();
  }

  Future<void> _addCustomType() async {
    final ctrl = TextEditingController();
    final name = await Get.defaultDialog<String>(
      title: 'Add Transaction Type',
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Type name', hintText: 'e.g. loan'),
      ),
      textConfirm: 'Add',
      textCancel: 'Cancel',
      onConfirm: () => Get.back(result: ctrl.text.trim()),
    );
    if (name != null && name.isNotEmpty) {
      await Get.find<TransactionController>().addCustomTransactionType(name);
      setState(() => _type = name);
    }
    ctrl.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final ctrl = Get.find<TransactionController>();
    final tx = TransactionModel(
      id: widget.transaction?.id,
      amount: double.parse(_amountCtrl.text),
      date: _date,
      category: _category,
      type: _type,
      merchant: _merchantCtrl.text.isEmpty ? null : _merchantCtrl.text,
      notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
      paymentMethod: _paymentMethod,
      tags: _tagsCtrl.text.isEmpty ? null : _tagsCtrl.text,
      isArchived: widget.transaction?.isArchived ?? false,
    );
    if (_isEditing) {
      ctrl.editTransaction(tx);
    } else {
      ctrl.addTransaction(tx);
    }
    Get.back();
  }
}
