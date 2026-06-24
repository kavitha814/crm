import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/screens/widgets.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../screens/crm_scaffold.dart';
import 'package:intl/intl.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedVendorId;
  final _amountController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _selectedMode;
  final _referenceController = TextEditingController();
  final _remarksController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  void _savePayment() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(paymentCrudProvider.notifier).recordPayment(
      vendorId: _selectedVendorId!,
      amount: double.parse(_amountController.text),
      paymentDate: _selectedDate,
      paymentMode: _selectedMode ?? 'CASH',
      reference: _referenceController.text.trim(),
      remarks: _remarksController.text.trim(),
    );
    // Refresh providers
    ref.invalidate(paymentsDueProvider);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 800;
    final vendorsAsync = ref.watch(vendorsProvider(''));
    final modes = ['CASH', 'UPI', 'BANK', 'CHEQUE'];
    return CrmScaffold(
      title: 'Record Payment',
      selectedIndex: 1,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWeb ? 32 : 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              vendorsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error loading vendors: $e'),
                data: (vendors) => DropdownField<String>(
                  label: 'Vendor',
                  value: _selectedVendorId,
                  items: vendors.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                  onChanged: (v) => setState(() => _selectedVendorId = v),
                  validator: (v) => v == null || v.isEmpty ? 'Select vendor' : null,
                ),
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Amount',
                controller: _amountController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DatePickerField(
                      label: 'Payment Date',
                      selectedDate: _selectedDate,
                      onTap: _pickDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownField<String>(
                label: 'Payment Mode',
                value: _selectedMode,
                items: modes.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (v) => setState(() => _selectedMode = v),
                validator: (v) => v == null || v.isEmpty ? 'Select mode' : null,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Reference No.',
                controller: _referenceController,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Remarks',
                controller: _remarksController,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                  const SizedBox(width: 12),
                  AppButton(onPressed: _savePayment, child: const Text('Save')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
