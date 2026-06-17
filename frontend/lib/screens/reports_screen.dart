import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../providers.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'crm_scaffold.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String? _selectedEventId;
  String _selectedEventName = '';

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsProvider);
    final width = MediaQuery.of(context).size.width;
    final isWeb = width > 800;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    // Get list of events to populate dropdown
    List<Event> eventsList = [];
    eventsAsync.whenData((list) {
      eventsList = list;
      if (_selectedEventId == null && list.isNotEmpty) {
        _selectedEventId = list.first.id;
        _selectedEventName = list.first.name;
      }
    });

    return CrmScaffold(
      title: 'Analytical Reports',
      selectedIndex: 3,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWeb ? 32 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text('Reports & Analytics', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 4),
            const Text('Generate and download financial sheets and vendor rosters', style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 32),

            // Dropdown selector
            if (eventsList.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    children: [
                      const Text('Select Event: ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedEventId,
                            onChanged: (newId) {
                              if (newId != null) {
                                final selected = eventsList.firstWhere((e) => e.id == newId);
                                setState(() {
                                  _selectedEventId = newId;
                                  _selectedEventName = selected.name;
                                });
                              }
                            },
                            items: eventsList.map((e) {
                              return DropdownMenuItem<String>(value: e.id, child: Text(e.name));
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ] else if (eventsAsync.isLoading) ...[
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 24),
            ] else ...[
              Container(
                height: 150,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
                child: const Text('Create an event to view reports.', style: TextStyle(color: AppColors.textMuted)),
              ),
              const SizedBox(height: 24),
            ],

            // If an event is selected, display report KPIs
            if (_selectedEventId != null)
              ref.watch(eventSummaryProvider(_selectedEventId!)).when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('Error loading report KPIs: $e'),
                    data: (summary) {
                      // Fetch list of vendors for this event to find "Top Vendors by Revenue"
                      final vendorsAsync = ref.watch(vendorsProvider(_selectedEventId!));

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Statistics Cards Grid
                          GridView.count(
                            crossAxisCount: isWeb ? 4 : 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: isWeb ? 1.6 : 1.3,
                            children: [
                              _buildSummaryCard('Total Vendors', summary.totalVendors.toString(), AppColors.primary),
                              _buildSummaryCard('Collected Billed', currencyFormatter.format(summary.collectedAmount), AppColors.paid),
                              _buildSummaryCard('Outstanding', currencyFormatter.format(summary.outstandingAmount), AppColors.partial),
                              _buildSummaryCard('Payments Pending', summary.paymentsDueCount.toString(), AppColors.pending),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Secondary status counters
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildCounter('Paid', summary.paidVendors, AppColors.paid),
                                  _buildCounter('Partial', summary.partialVendors, AppColors.partial),
                                  _buildCounter('Pending', summary.pendingVendors, AppColors.pending),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Splitting Top Vendors and Export Actions
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top vendors list
                              Expanded(
                                flex: isWeb ? 1 : 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Top Vendors by Revenue', style: Theme.of(context).textTheme.titleLarge),
                                    const SizedBox(height: 16),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: AppColors.border),
                                      ),
                                      child: vendorsAsync.when(
                                        loading: () => const Center(child: CircularProgressIndicator()),
                                        error: (e, _) => Text('Error loading top vendors: $e'),
                                        data: (vendors) {
                                          if (vendors.isEmpty) {
                                            return const Padding(
                                              padding: EdgeInsets.all(24),
                                              child: Center(child: Text('No vendors registered yet.')),
                                            );
                                          }
                                          // Sort descending by paid amount
                                          final sorted = List<Vendor>.from(vendors);
                                          sorted.sort((a, b) => b.paidAmount.compareTo(a.paidAmount));

                                          final topThree = sorted.take(3).toList();

                                          return ListView.separated(
                                            shrinkWrap: true,
                                            physics: const NeverScrollableScrollPhysics(),
                                            itemCount: topThree.length,
                                            separatorBuilder: (context, i) => const Divider(color: AppColors.border, height: 1),
                                            itemBuilder: (context, i) {
                                              final v = topThree[i];
                                              return ListTile(
                                                leading: CircleAvatar(
                                                  backgroundColor: AppColors.primary.withOpacity(0.1),
                                                  child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                                ),
                                                title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                                subtitle: Text(v.businessName.isNotEmpty ? v.businessName : 'Private Vendor'),
                                                trailing: Text(
                                                  currencyFormatter.format(v.paidAmount),
                                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.paid, fontSize: 14),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isWeb) const SizedBox(width: 32),

                              // Export Actions card
                              if (isWeb)
                                Expanded(
                                  child: Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Document Export Center',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                                          ),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'Download physical spreadsheets and documents with up-to-date stall registrations.',
                                            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                                          ),
                                          const SizedBox(height: 24),
                                          ElevatedButton.icon(
                                            onPressed: () => _downloadExcel(context),
                                            icon: const Icon(Icons.grid_on),
                                            label: const Text('Export Excel Sheet'),
                                            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                                          ),
                                          const SizedBox(height: 12),
                                          OutlinedButton.icon(
                                            onPressed: () => _downloadPdf(context),
                                            icon: const Icon(Icons.picture_as_pdf),
                                            label: const Text('Export PDF Document'),
                                            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                            ],
                          ),
                          
                          if (!isWeb) ...[
                            const SizedBox(height: 24),
                            // Exports for Mobile layout
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _downloadPdf(context),
                                    icon: const Icon(Icons.picture_as_pdf),
                                    label: const Text('Export PDF'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _downloadExcel(context),
                                    icon: const Icon(Icons.grid_on),
                                    label: const Text('Export Excel'),
                                  ),
                                ),
                              ],
                            ),
                          ]
                        ],
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildCounter(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    );
  }

  Future<void> _downloadExcel(BuildContext context) async {
    if (_selectedEventId == null) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exporting Excel...')));
    try {
      await ApiService().downloadExcelReport(_selectedEventId!, _selectedEventName);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel downloaded successfully!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to download Excel: $e')));
      }
    }
  }

  Future<void> _downloadPdf(BuildContext context) async {
    if (_selectedEventId == null) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exporting PDF...')));
    try {
      await ApiService().downloadPdfReport(_selectedEventId!, _selectedEventName);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF downloaded successfully!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to download PDF: $e')));
      }
    }
  }
}
