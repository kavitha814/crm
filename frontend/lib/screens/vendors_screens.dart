import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models.dart';
import '../providers.dart';
import '../theme.dart';
import 'crm_scaffold.dart';

class VendorsListScreen extends ConsumerStatefulWidget {
  final String eventId;
  const VendorsListScreen({Key? key, required this.eventId}) : super(key: key);

  @override
  ConsumerState<VendorsListScreen> createState() => _VendorsListScreenState();
}

class _VendorsListScreenState extends ConsumerState<VendorsListScreen> {
  String _searchQuery = '';
  int _activeTab = 0; // 0 = All, 1 = Paid, 2 = Partial, 3 = Pending

  @override
  Widget build(BuildContext context) {
    final vendorsAsync = ref.watch(vendorsProvider(widget.eventId));
    final width = MediaQuery.of(context).size.width;
    final isWeb = width > 800;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return CrmScaffold(
      title: 'Vendors Directory',
      selectedIndex: 1,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWeb ? 32 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go('/events/${widget.eventId}'),
                ),
                const SizedBox(width: 8),
                Text('Vendors List', style: Theme.of(context).textTheme.headlineLarge),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () => context.go('/events/${widget.eventId}/vendors/add'),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Vendor'),
                )
              ],
            ),
            const SizedBox(height: 24),

            // Search Bar
            TextField(
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase();
                });
              },
              decoration: const InputDecoration(
                hintText: 'Search vendors by name, business or stall...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),

            vendorsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (vendors) {
                // Filter logic
                final filtered = vendors.where((v) {
                  final matchesSearch = v.name.toLowerCase().contains(_searchQuery) ||
                      v.businessName.toLowerCase().contains(_searchQuery) ||
                      v.stallNumber.toLowerCase().contains(_searchQuery);
                  
                  if (!matchesSearch) return false;

                  if (_activeTab == 1) return v.status == 'PAID';
                  if (_activeTab == 2) return v.status == 'PARTIAL';
                  if (_activeTab == 3) return v.status == 'PENDING';
                  return true;
                }).toList();

                // Group counts for tabs
                final totalCount = vendors.length;
                final paidCount = vendors.where((v) => v.status == 'PAID').length;
                final partialCount = vendors.where((v) => v.status == 'PARTIAL').length;
                final pendingCount = vendors.where((v) => v.status == 'PENDING').length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tabs row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildTab(0, 'All ($totalCount)', _activeTab == 0),
                          _buildTab(1, 'Paid ($paidCount)', _activeTab == 1),
                          _buildTab(2, 'Partial ($partialCount)', _activeTab == 2),
                          _buildTab(3, 'Pending ($pendingCount)', _activeTab == 3),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Vendors List Grid/Layout
                    filtered.isEmpty
                        ? Container(
                            height: 200,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Text('No matching vendors found.', style: TextStyle(color: AppColors.textMuted)),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filtered.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isWeb ? 2 : 1,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: isWeb ? 3.0 : 3.5,
                            ),
                            itemBuilder: (context, index) {
                              final vendor = filtered[index];
                              final remaining = vendor.totalAmount - vendor.paidAmount;

                              return Card(
                                child: InkWell(
                                  onTap: () => context.go('/vendors/${vendor.id}'),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        // Category Avatar
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(_getCategoryIcon(vendor.category), color: AppColors.primary, size: 24),
                                        ),
                                        const SizedBox(width: 16),

                                        // Vendor Details
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                vendor.name,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textDark),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                vendor.businessName.isNotEmpty ? vendor.businessName : 'Private Vendor',
                                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: AppColors.background,
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: Text(
                                                      'Stall ${vendor.stallNumber}',
                                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted),
                                                    ),
                                                  )
                                                ],
                                              )
                                            ],
                                          ),
                                        ),

                                        // Status Widget
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            _buildStatusBadge(vendor.status),
                                            const SizedBox(height: 6),
                                            Text(
                                              remaining > 0 ? currencyFormatter.format(remaining) : 'Paid',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: remaining > 0 ? AppColors.textMuted : AppColors.paid,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(int tabIndex, String label, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isActive,
        onSelected: (val) {
          if (val) {
            setState(() {
              _activeTab = tabIndex;
            });
          }
        },
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isActive ? Colors.white : AppColors.textMuted,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isActive ? AppColors.primary : AppColors.border),
        ),
      ),
    );
  }
}

// --- Vendor Details Screen (Profile View and History Logs) ---

class VendorDetailsScreen extends ConsumerWidget {
  final String vendorId;
  const VendorDetailsScreen({Key? key, required this.vendorId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorAsync = ref.watch(vendorDetailsProvider(vendorId));
    final historyAsync = ref.watch(vendorHistoryProvider(vendorId));
    
    final width = MediaQuery.of(context).size.width;
    final isWeb = width > 800;
    final currencyFormatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return CrmScaffold(
      title: 'Vendor Details',
      selectedIndex: 1,
      body: vendorAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (vendor) {
          final balance = vendor.totalAmount - vendor.paidAmount;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isWeb ? 32 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button & Name Title Header
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => context.go('/events/${vendor.eventId}/vendors'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(vendor.name, style: Theme.of(context).textTheme.headlineMedium),
                              const SizedBox(width: 12),
                              _buildStatusBadge(vendor.status),
                            ],
                          ),
                          if (vendor.businessName.isNotEmpty)
                            Text(vendor.businessName, style: const TextStyle(color: AppColors.textMuted, fontSize: 16)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Responsive Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Column 1: Basic Profiles and Details Card
                    Expanded(
                      flex: isWeb ? 1 : 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Basic Information', style: Theme.of(context).textTheme.titleLarge),
                                  const SizedBox(height: 20),
                                  _buildInfoRow('Business Name', vendor.businessName.isNotEmpty ? vendor.businessName : 'Not Set'),
                                  _buildInfoRow('Phone Number', vendor.phone),
                                  _buildInfoRow('WhatsApp Number', vendor.whatsapp.isNotEmpty ? vendor.whatsapp : 'Not Set'),
                                  _buildInfoRow('Category', vendor.category.isNotEmpty ? vendor.category : 'Not Set'),
                                  const Divider(color: AppColors.border, height: 32),
                                  Text('Current Event Assignment', style: Theme.of(context).textTheme.titleLarge),
                                  const SizedBox(height: 20),
                                  _buildInfoRow('Registered Event', vendor.eventName),
                                  _buildInfoRow('Assigned Stall', 'Stall ${vendor.stallNumber}'),
                                  _buildInfoRow('Total Amount', currencyFormatter.format(vendor.totalAmount)),
                                  _buildInfoRow('Paid So Far', currencyFormatter.format(vendor.paidAmount)),
                                  _buildInfoRow('Balance Outstanding', currencyFormatter.format(balance), isHighlight: balance > 0),
                                  
                                  if (vendor.notes.isNotEmpty) ...[
                                    const Divider(color: AppColors.border, height: 32),
                                    const Text('Notes', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
                                    const SizedBox(height: 8),
                                    Text(vendor.notes, style: const TextStyle(color: AppColors.textMuted)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Contact Shortcuts buttons row
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _callNumber(vendor.phone),
                                  icon: const Icon(Icons.phone),
                                  label: const Text('Call Vendor'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _sendWhatsApp(vendor.phone, vendor.name, vendor.eventName, balance),
                                  icon: const Icon(Icons.chat_bubble_outline),
                                  label: const Text('WhatsApp'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (balance > 0)
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => context.go('/vendors/${vendor.id}/record-payment'),
                                    icon: const Icon(Icons.payment),
                                    label: const Text('Record Payment'),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isWeb) const SizedBox(width: 32),

                    // Column 2: Historical timelining & cumulative stats
                    if (isWeb)
                      Expanded(
                        flex: 1,
                        child: historyAsync.when(
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Text('Failed to load history: $e'),
                          data: (history) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (history.isReturningVendor)
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    margin: const EdgeInsets.only(bottom: 20),
                                    decoration: BoxDecoration(
                                      color: AppColors.paidBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.paid.withOpacity(0.2)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.verified, color: AppColors.paid),
                                        const SizedBox(width: 12),
                                        const Text(
                                          'Returning Trusted Vendor',
                                          style: TextStyle(color: AppColors.paid, fontWeight: FontWeight.bold),
                                        )
                                      ],
                                    ),
                                  ),

                                Text('Historical Statistics', style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 16),
                                GridView.count(
                                  crossAxisCount: 2,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 2.0,
                                  children: [
                                    _buildSmallStatsCard('Events Attended', history.eventsAttended.toString()),
                                    _buildSmallStatsCard('Total Paid Billed', currencyFormatter.format(history.totalRevenue)),
                                  ],
                                ),
                                const SizedBox(height: 32),

                                Text('Registered Event History', style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 16),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: history.historyItems.length,
                                    separatorBuilder: (context, idx) => const Divider(color: AppColors.border, height: 1),
                                    itemBuilder: (context, idx) {
                                      final item = history.historyItems[idx];
                                      return ListTile(
                                        title: Text(item.eventName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        subtitle: Text('Year ${item.year} • Stall ${item.stallNumber}'),
                                        trailing: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(currencyFormatter.format(item.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                            Text(item.status, style: TextStyle(fontSize: 10, color: item.status == 'PAID' ? AppColors.paid : AppColors.partial)),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      )
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
              color: isHighlight ? AppColors.pending : AppColors.textDark,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallStatsCard(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11), overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          ],
        ),
      ),
    );
  }
}

// Global Category Icons mapper
IconData _getCategoryIcon(String category) {
  final cat = category.toLowerCase();
  if (cat.contains('food') || cat.contains('beverage') || cat.contains('cafe')) {
    return Icons.fastfood;
  } else if (cat.contains('cloth') || cat.contains('fashion') || cat.contains('wear')) {
    return Icons.checkroom;
  } else if (cat.contains('real estate') || cat.contains('property')) {
    return Icons.home_work;
  } else if (cat.contains('plant') || cat.contains('decor') || cat.contains('flower')) {
    return Icons.local_florist;
  } else if (cat.contains('craft') || cat.contains('handmade')) {
    return Icons.brush;
  }
  return Icons.store;
}

// Global Status Badge Widget builder
Widget _buildStatusBadge(String status) {
  Color bg;
  Color text;
  switch (status.toUpperCase()) {
    case 'PAID':
      bg = AppColors.paidBg;
      text = AppColors.paid;
      break;
    case 'PARTIAL':
      bg = AppColors.partialBg;
      text = AppColors.partial;
      break;
    default:
      bg = AppColors.pendingBg;
      text = AppColors.pending;
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      status,
      style: TextStyle(
        color: text,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

// URL triggers helpers
Future<void> _callNumber(String phone) async {
  final Uri url = Uri.parse('tel:$phone');
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  }
}

Future<void> _sendWhatsApp(String phone, String vendorName, String eventName, double outstanding) async {
  String message = "Hi $vendorName, this is a reminder regarding your booking for the event $eventName. ";
  if (outstanding > 0) {
    message += "Your outstanding balance of ₹${outstanding.toStringAsFixed(0)} is due. Please make the payment soon. Thank you!";
  } else {
    message += "We have successfully registered your stall details. Thank you!";
  }
  
  final Uri url = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  }
}
