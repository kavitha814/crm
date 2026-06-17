import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../providers.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'crm_scaffold.dart';

class EventsListScreen extends ConsumerWidget {
  const EventsListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsProvider);
    final width = MediaQuery.of(context).size.width;
    final isWeb = width > 800;

    return CrmScaffold(
      title: 'Events Manager',
      selectedIndex: 1,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWeb ? 32 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Events', style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 4),
                    const Text('List and track active event vendor registers', style: TextStyle(color: AppColors.textMuted)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddEventDialog(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Event'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            eventsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (events) {
                if (events.isEmpty) {
                  return Container(
                    height: 200,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text('No events created. Click Add Event to create one!', style: TextStyle(color: AppColors.textMuted)),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: events.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWeb ? 3 : 1,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: 2.2,
                  ),
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return Card(
                      child: InkWell(
                        onTap: () => context.go('/events/${event.id}'),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          event.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today, size: 12, color: AppColors.textMuted),
                                            const SizedBox(width: 4),
                                            Text(
                                              DateFormat('dd MMM yyyy').format(event.date),
                                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.arrow_forward, color: AppColors.primary, size: 18),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${event.totalVendors} Vendors registered',
                                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                                  ),
                                  if (event.totalOutstanding > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.partialBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${_formatCompactCurrency(event.totalOutstanding)} Pending',
                                        style: const TextStyle(color: AppColors.partial, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.paidBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Fully Paid',
                                        style: const TextStyle(color: AppColors.paid, fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    )
                                ],
                              )
                            ],
                          ),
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

  void _showAddEventDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final locController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Create New Event', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Event Name', hintText: 'e.g. Startup Expo 2026'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: locController,
                    decoration: const InputDecoration(labelText: 'Location', hintText: 'e.g. HITEX Exhibition Centre'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Event Date: ${DateFormat('dd MMM yyyy').format(selectedDate)}'),
                      TextButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (date != null) {
                            setState(() {
                              selectedDate = date;
                            });
                          }
                        },
                        child: const Text('Change'),
                      ),
                    ],
                  )
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) return;
                    await ref.read(eventsProvider.notifier).addEvent(
                      nameController.text.trim(),
                      selectedDate,
                      locController.text.trim(),
                    );
                    if (context.mounted) {
                      ref.invalidate(dashboardStatsProvider);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save Event'),
                )
              ],
            );
          }
        );
      },
    );
  }
}

// --- Event Details Screen (KPI Metrics Dashboard for Single Event) ---

class EventDetailsScreen extends ConsumerWidget {
  final String eventId;
  const EventDetailsScreen({Key? key, required this.eventId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(eventSummaryProvider(eventId));
    final eventAsync = ref.watch(eventsProvider);
    final width = MediaQuery.of(context).size.width;
    final isWeb = width > 800;

    // Load event basic detail
    Event? event;
    eventAsync.whenData((list) {
      try {
        event = list.firstWhere((e) => e.id == eventId);
      } catch (_) {}
    });

    final eventName = event?.name ?? 'Event Details';

    return CrmScaffold(
      title: eventName,
      selectedIndex: 1,
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (summary) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(isWeb ? 32 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back),
                                onPressed: () => context.go('/events'),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  eventName,
                                  style: Theme.of(context).textTheme.headlineLarge,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 48),
                            child: Text(
                              event != null 
                                ? '${DateFormat('dd MMMM yyyy').format(event!.date)} • ${event!.location}'
                                : 'Event Dashboard',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isWeb)
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _handlePdfExport(context, eventName),
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('Export PDF'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () => _handleExcelExport(context, eventName),
                            icon: const Icon(Icons.grid_on),
                            label: const Text('Export Excel'),
                          ),
                        ],
                      )
                  ],
                ),
                const SizedBox(height: 32),

                // Grid of KPI Statistics
                GridView.count(
                  crossAxisCount: isWeb ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isWeb ? 1.8 : 1.3,
                  children: [
                    _buildMetricCard(context, 'Total Vendors', summary.totalVendors.toString(), Icons.people, AppColors.primary),
                    _buildMetricCard(context, 'Paid', summary.paidVendors.toString(), Icons.check_circle, AppColors.paid),
                    _buildMetricCard(context, 'Partial', summary.partialVendors.toString(), Icons.adjust, AppColors.partial),
                    _buildMetricCard(context, 'Pending', summary.pendingVendors.toString(), Icons.info_outline, AppColors.pending),
                  ],
                ),
                const SizedBox(height: 20),

                // Financial stats
                GridView.count(
                  crossAxisCount: isWeb ? 3 : 1,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: isWeb ? 3.0 : 4.0,
                  children: [
                    _buildStatCard('Collected', _formatCompactCurrency(summary.collectedAmount), AppColors.paid),
                    _buildStatCard('Outstanding', _formatCompactCurrency(summary.outstandingAmount), AppColors.partial),
                    _buildStatCard('Payments Due', summary.paymentsDueCount.toString(), AppColors.pending),
                  ],
                ),
                const SizedBox(height: 32),

                // Responsive two-column splits
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quick Action lists
                    Expanded(
                      flex: isWeb ? 1 : 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Manage Vendors', style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 16),
                          _buildShortcutRow(
                            context,
                            Icons.person_add,
                            'Add Vendor registration',
                            'Add new stall details, category and set pricing',
                            () => context.go('/events/$eventId/vendors/add'),
                          ),
                          _buildShortcutRow(
                            context,
                            Icons.view_list,
                            'View Vendor directory',
                            'Search, filter and manage payments of all vendors',
                            () => context.go('/events/$eventId/vendors'),
                          ),
                          _buildShortcutRow(
                            context,
                            Icons.payment,
                            'Record payment collections',
                            'Log a partial or full payment entry for this event',
                            () => context.go('/payments-due'),
                          ),
                          if (!isWeb) ...[
                            const SizedBox(height: 24),
                            // Exports on Mobile
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _handlePdfExport(context, eventName),
                                    child: const Text('Export PDF'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _handleExcelExport(context, eventName),
                                    child: const Text('Export Excel'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (isWeb) const SizedBox(width: 32),
                    
                    // Recent Activity log split
                    if (isWeb)
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Event Recent Activity', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 16),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: summary.recentActivity.isEmpty
                                  ? const Padding(
                                      padding: EdgeInsets.all(32),
                                      child: Center(
                                        child: Text(
                                          'No recent payments logged.',
                                          style: TextStyle(color: AppColors.textMuted),
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: summary.recentActivity.length,
                                      separatorBuilder: (context, index) => const Divider(color: AppColors.border, height: 1),
                                      itemBuilder: (context, index) {
                                        final act = summary.recentActivity[index];
                                        return ListTile(
                                          leading: CircleAvatar(
                                            backgroundColor: AppColors.paidBg,
                                            child: const Icon(Icons.monetization_on_outlined, color: AppColors.paid, size: 18),
                                          ),
                                          title: Text(
                                            act.message,
                                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                                          ),
                                          subtitle: Text(
                                            DateFormat('dd MMM hh:mm a').format(act.timestamp),
                                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w500, fontSize: 13)),
                Icon(icon, color: color.withOpacity(0.8), size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ],
            ),
            Container(
              height: 8,
              width: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildShortcutRow(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: onTap,
      ),
    );
  }

  Future<void> _handlePdfExport(BuildContext context, String eventName) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating PDF Report...')));
    try {
      await ApiService().downloadPdfReport(eventId, eventName);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF downloaded successfully!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to download PDF: $e')));
      }
    }
  }

  Future<void> _handleExcelExport(BuildContext context, String eventName) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating Excel Report...')));
    try {
      await ApiService().downloadExcelReport(eventId, eventName);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel downloaded successfully!')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to download Excel: $e')));
      }
    }
  }
}

// Compact currency formatting utility
String _formatCompactCurrency(double amount) {
  if (amount >= 100000) {
    return '₹${(amount / 100000).toStringAsFixed(2)}L';
  } else if (amount >= 1000) {
    return '₹${(amount / 1000).toStringAsFixed(0)}K';
  } else {
    return '₹${amount.toStringAsFixed(0)}';
  }
}
