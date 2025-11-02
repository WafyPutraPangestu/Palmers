import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:intl/intl.dart';

class AdminOrderFilterSummary extends StatelessWidget {
  final String? status;
  final String? dateFrom;
  final String? dateTo;
  final int? userId;
  final String? userName;
  final VoidCallback onClearFilters;

  const AdminOrderFilterSummary({
    super.key,
    this.status,
    this.dateFrom,
    this.dateTo,
    this.userId,
    this.userName,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final activeFilters = <Widget>[];

    // Status filter chip
    if (status != null) {
      activeFilters.add(
        _buildFilterChip(
          context,
          label: _getStatusLabel(status!),
          icon: Icons.label,
          onRemove: () => onClearFilters(),
        ),
      );
    }

    // Date range filter chip
    if (dateFrom != null || dateTo != null) {
      final dateFormat = DateFormat('dd/MM');
      String dateLabel = 'Tanggal: ';
      if (dateFrom != null && dateTo != null) {
        dateLabel +=
            '${dateFormat.format(DateTime.parse(dateFrom!))} - ${dateFormat.format(DateTime.parse(dateTo!))}';
      } else if (dateFrom != null) {
        dateLabel += 'dari ${dateFormat.format(DateTime.parse(dateFrom!))}';
      } else if (dateTo != null) {
        dateLabel += 'sampai ${dateFormat.format(DateTime.parse(dateTo!))}';
      }

      activeFilters.add(
        _buildFilterChip(
          context,
          label: dateLabel,
          icon: Icons.date_range,
          onRemove: () => onClearFilters(),
        ),
      );
    }

    // User filter chip
    if (userId != null && userName != null) {
      activeFilters.add(
        _buildFilterChip(
          context,
          label: userName!,
          icon: Icons.person,
          onRemove: () => onClearFilters(),
        ),
      );
    }

    if (activeFilters.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.primaryContainer.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.filter_alt,
                size: 16,
                color: context.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Filter Aktif:',
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onClearFilters,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                ),
                child: Text(
                  'Hapus Semua',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: activeFilters),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorScheme.primary.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: 14,
              color: context.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'paid':
        return 'Sudah Dibayar';
      case 'processing':
        return 'Sedang Diproses';
      case 'shipped':
        return 'Sedang Dikirim';
      case 'delivered':
        return 'Sudah Diterima';
      case 'cancelled':
        return 'Dibatalkan';
      case 'failed':
        return 'Gagal';
      default:
        return status;
    }
  }
}
