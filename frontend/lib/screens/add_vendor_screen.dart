import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/screens/widgets.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import '../screens/crm_scaffold.dart';
import 'package:intl/intl.dart';

class AddVendorScreen extends ConsumerStatefulWidget {
  const AddVendorScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AddVendorScreen> createState() => _AddVendorScreenState();
}

class _AddVendorScreenState extends ConsumerState<AddVendorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _businessController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _stallController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _paidAmountController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedCategory;
  String? _selectedEventId;

  @override
  void dispose() {
    _nameController.dispose();
    _businessController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _stallController.dispose();
    _totalAmountController.dispose();
    _paidAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveVendor() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final total = double.tryParse(_totalAmountController.text) ?? 0.0;
    final paid = double.tryParse(_paidAmountController.text) ?? 0.0;
    // Assuming a provider exists to handle vendor creation
    await ref.read(vendorCrudProvider.notifier).addVendor(
      name: _nameController.text.trim(),
      businessName: _businessController.text.trim(),
      phone: _phoneController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      category: _selectedCategory ?? 'General',
      stallNumber: _stallController.text.trim(),
      totalAmount: total,
      paidAmount: paid,
      eventId: _selectedEventId ?? '',
      notes: _notesController.text.trim(),
    );
    // Refresh relevant providers
    ref.invalidate(vendorsProvider(''));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 800;
    final eventsAsync = ref.watch(eventsProvider);
    final categories = ['Food', 'Clothing', 'Real Estate', 'Plants', 'Crafts', 'Other'];
    return CrmScaffold(
      title: 'Add Vendor',
      selectedIndex: 1,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWeb ? 32 : 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFormField(
                label: 'Vendor Name',
                controller: _nameController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Business Name',
                controller: _businessController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Phone',
                controller: _phoneController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'WhatsApp (optional)',
                controller: _whatsappController,
              ),
              const SizedBox(height: 16),
              DropdownField<String>(
                label: 'Category',
                value: _selectedCategory,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                validator: (v) => v == null || v.isEmpty ? 'Select category' : null,
              ),
              const SizedBox(height: 16),
              // Event selector
              eventsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error loading events: $e'),
                data: (events) => DropdownField<String>(
                  label: 'Assign to Event',
                  value: _selectedEventId,
                  items: events
                      .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedEventId = v),
                  validator: (v) => v == null || v.isEmpty ? 'Select event' : null,
                ),
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Stall Number',
                controller: _stallController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Total Amount',
                controller: _totalAmountController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                // numeric keyboard could be set via keyboardType but omitted for brevity
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Paid Amount',
                controller: _paidAmountController,
                validator: (v) {
                  final total = double.tryParse(_totalAmountController.text) ?? 0.0;
                  final paid = double.tryParse(v ?? '') ?? 0.0;
                  if (paid > total) return 'Paid cannot exceed total';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppFormField(
                label: 'Notes (optional)',
                controller: _notesController,
                obscureText: false,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  AppButton(
                    onPressed: _saveVendor,
                    child: const Text('Save Vendor'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
