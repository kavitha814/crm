import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers.dart';
import '../theme.dart';
import 'crm_scaffold.dart';

class PaymentsDueScreen extends ConsumerStatefulWidget {
  const PaymentsDueScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PaymentsDueScreen> createState() => _PaymentsDueScreenState();
}

class _PaymentsDueScreenState extends ConsumerState<PaymentsDueScreen> {
  String _sortBy = 'Highest Due';

  @override
  Widget build(BuildContext context) {
    final duesAsync = ref.watch(paymentsDueProvider);
    final width = MediaQuery.of(context).size.width;
    final isWeb = width > 800;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return CrmScaffold(
      title: 'Payments Due Tracking',
      selectedIndex: 2,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWeb ? 32 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payments Due', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 4),
                    const Text('Track and send reminders to vendors with pending outstanding balances', style: TextStyle(color: AppColors.textMuted)),
                  ],
                ),
                DropdownButton<String>(
                  value: _sortBy,
                  items: <String>['Highest Due', 'Lowest Due', 'Stall Order'].map((String val) {
                    return DropdownMenuItem<String>(value: val, child: Text(val));
                  }).toList(),
                  onChanged: (newVal) {
                    if (newVal != null) {
                      setState(() {
                        _sortBy = newVal;
                      });
                    }
                  },
                )
              ],
            ),
            const SizedBox(height: 32),

            duesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (vendors) {
                if (vendors.isEmpty) {
                  return Container(
                    height: 250,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline, color: AppColors.paid, size: 48),
                        const SizedBox(height: 12),
                        Text('All clear! No pending balances due.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
                        Text('Great job with payment collections.', style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  );
                }

                // Sorting logic
                final sorted = List.from(vendors);
                if (_sortBy == 'Highest Due') {
                  sorted.sort((a, b) => (b.totalAmount - b.paidAmount).compareTo(a.totalAmount - a.paidAmount));
                } else if (_sortBy == 'Lowest Due') {
                  sorted.sort((a, b) => (a.totalAmount - a.paidAmount).compareTo(b.totalAmount - b.paidAmount));
                } else {
                  sorted.sort((a, b) => a.stallNumber.compareTo(b.stallNumber));
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sorted.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWeb ? 2 : 1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: isWeb ? 3.2 : 2.5,
                  ),
                  itemBuilder: (context, index) {
                    final vendor = sorted[index];
                    final dueAmount = vendor.totalAmount - vendor.paidAmount;

                    // Mock overdue times based on index for aesthetic realism
                    final overdueDays = 2 + (index * 3) % 7;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Stall & Info Label
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    vendor.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${vendor.eventName} • Stall ${vendor.stallNumber}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        'Due: ${currencyFormatter.format(dueAmount)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.pending),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '• Overdue by $overdueDays days',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),

                            // Action Shortcuts
                            Row(
                              children: [
                                // WhatsApp Action
                                IconButton(
                                  icon: const Icon(Icons.chat_bubble_outline, color: AppColors.paid),
                                  padding: const EdgeInsets.all(8),
                                  constraints: const BoxConstraints(),
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all(AppColors.paidBg),
                                  ),
                                  onPressed: () => _sendWhatsAppReminder(vendor.phone, vendor.name, vendor.eventName, dueAmount),
                                ),
                                const SizedBox(width: 10),
                                
                                // Phone Action
                                IconButton(
                                  icon: const Icon(Icons.phone_outlined, color: AppColors.primary),
                                  padding: const EdgeInsets.all(8),
                                  constraints: const BoxConstraints(),
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all(AppColors.primary.withOpacity(0.08)),
                                  ),
                                  onPressed: () => _callVendor(vendor.phone),
                                ),
                                const SizedBox(width: 10),

                                // Details Navigator Action
                                IconButton(
                                  icon: const Icon(Icons.info_outline, color: AppColors.textMuted),
                                  padding: const EdgeInsets.all(8),
                                  constraints: const BoxConstraints(),
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all(AppColors.background),
                                  ),
                                  onPressed: () => context.go('/vendors/${vendor.id}'),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _callVendor(String phone) async {
    final Uri url = Uri.parse('tel:$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _sendWhatsAppReminder(String phone, String name, String event, double due) async {
    final msg = "Hi $name, this is a friendly reminder that a balance due of ₹${due.toStringAsFixed(0)} is outstanding for your stall assignment at the event $event. Please record or execute the payment soon. Thanks!";
    final Uri url = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(msg)}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }
}
