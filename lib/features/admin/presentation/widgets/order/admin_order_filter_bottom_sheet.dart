import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/widgets/app_filter_chips.dart';
import 'package:palmers/features/admin/presentation/widgets/order/admin_order_date_filter.dart';

class AdminOrderFilterBottomSheet extends StatefulWidget {
  final String? initialStatus;
  final String? initialDateFrom;
  final String? initialDateTo;
  final int? initialUserId;
  final List<Map<String, dynamic>>? userOptions;
  final Function({
    String? status,
    String? dateFrom,
    String? dateTo,
    int? userId,
  })
  onApplyFilters;

  const AdminOrderFilterBottomSheet({
    super.key,
    this.initialStatus,
    this.initialDateFrom,
    this.initialDateTo,
    this.initialUserId,
    this.userOptions,
    required this.onApplyFilters,
  });

  @override
  State<AdminOrderFilterBottomSheet> createState() =>
      _AdminOrderFilterBottomSheetState();
}

class _AdminOrderFilterBottomSheetState
    extends State<AdminOrderFilterBottomSheet> {
  late String? selectedStatus;
  late String? selectedDateFrom;
  late String? selectedDateTo;
  late int? selectedUserId;

  static final List<FilterOption<String?>> _statusFilterOptions = [
    FilterOption(label: 'Semua Status', value: null, icon: Icons.apps),
    FilterOption(
      label: 'Menunggu Pembayaran',
      value: 'pending',
      icon: Icons.pending,
    ),
    FilterOption(label: 'Sudah Dibayar', value: 'paid', icon: Icons.payment),
    FilterOption(
      label: 'Sedang Diproses',
      value: 'processing',
      icon: Icons.settings,
    ),
    FilterOption(
      label: 'Sedang Dikirim',
      value: 'shipped',
      icon: Icons.local_shipping,
    ),
    FilterOption(
      label: 'Sudah Diterima',
      value: 'delivered',
      icon: Icons.check_circle,
    ),
    FilterOption(label: 'Dibatalkan', value: 'cancelled', icon: Icons.cancel),
    FilterOption(label: 'Gagal', value: 'failed', icon: Icons.error),
  ];

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.initialStatus;
    selectedDateFrom = widget.initialDateFrom;
    selectedDateTo = widget.initialDateTo;
    selectedUserId = widget.initialUserId;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colorScheme.onSurfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Row(
              children: [
                Icon(Icons.filter_list, color: context.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Filter Pesanan',
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _clearAllFilters,
                  child: Text(
                    'Reset',
                    style: TextStyle(color: context.colorScheme.error),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Status Filter
            Text(
              'Status Pesanan',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            AppFilterChips<String?>(
              options: _statusFilterOptions,
              selectedValue: selectedStatus,
              onChanged: (value) => setState(() => selectedStatus = value),
            ),
            const SizedBox(height: 20),

            // Date Range Filter
            Text(
              'Rentang Tanggal',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            AdminOrderDateFilter(
              dateFrom: selectedDateFrom,
              dateTo: selectedDateTo,
              onDateRangeSelected: (dateFrom, dateTo) {
                setState(() {
                  selectedDateFrom = dateFrom;
                  selectedDateTo = dateTo;
                });
              },
            ),

            // User Filter (if available)
            if (widget.userOptions != null) ...[
              const SizedBox(height: 20),
              Text(
                'Customer',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _buildUserFilter(),
            ],

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _applyFilters,
                    child: const Text('Terapkan Filter'),
                  ),
                ),
              ],
            ),

            // Bottom padding for safe area
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildUserFilter() {
    final List<FilterOption<int?>> userFilterOptions = [
      FilterOption(label: 'Semua Customer', value: null, icon: Icons.people),
      ...widget.userOptions!.map(
        (user) => FilterOption<int?>(
          label: '${user['name']} (${user['email']})',
          value: user['id'] as int?,
          icon: Icons.person,
        ),
      ),
    ];

    return AppFilterChips<int?>(
      options: userFilterOptions,
      selectedValue: selectedUserId,
      onChanged: (value) => setState(() => selectedUserId = value),
    );
  }

  void _clearAllFilters() {
    setState(() {
      selectedStatus = null;
      selectedDateFrom = null;
      selectedDateTo = null;
      selectedUserId = null;
    });
  }

  void _applyFilters() {
    widget.onApplyFilters(
      status: selectedStatus,
      dateFrom: selectedDateFrom,
      dateTo: selectedDateTo,
      userId: selectedUserId,
    );
    Navigator.pop(context);
  }
}
