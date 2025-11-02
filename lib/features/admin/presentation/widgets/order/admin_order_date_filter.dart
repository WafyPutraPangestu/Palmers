import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:intl/intl.dart';

class AdminOrderDateFilter extends StatelessWidget {
  final String? dateFrom;
  final String? dateTo;
  final Function(String?, String?) onDateRangeSelected;

  const AdminOrderDateFilter({
    super.key,
    this.dateFrom,
    this.dateTo,
    required this.onDateRangeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.date_range,
          size: 20,
          color: context.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _buildDateButton(
                  context,
                  label: 'Dari Tanggal',
                  date: dateFrom,
                  onTap: () => _selectFromDate(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDateButton(
                  context,
                  label: 'Sampai Tanggal',
                  date: dateTo,
                  onTap: () => _selectToDate(context),
                ),
              ),
              if (dateFrom != null || dateTo != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => onDateRangeSelected(null, null),
                  icon: Icon(
                    Icons.clear,
                    size: 20,
                    color: context.colorScheme.error,
                  ),
                  tooltip: 'Hapus Filter Tanggal',
                  style: IconButton.styleFrom(
                    minimumSize: const Size(32, 32),
                    padding: const EdgeInsets.all(4),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateButton(
    BuildContext context, {
    required String label,
    required String? date,
    required VoidCallback onTap,
  }) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final displayText = date != null
        ? dateFormat.format(DateTime.parse(date))
        : label;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: BorderSide(
          color: date != null
              ? context.colorScheme.primary
              : context.colorScheme.outline,
        ),
        backgroundColor: date != null
            ? context.colorScheme.primaryContainer.withOpacity(0.1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: date != null
                ? context.colorScheme.primary
                : context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              displayText,
              style: context.textTheme.labelMedium?.copyWith(
                color: date != null
                    ? context.colorScheme.primary
                    : context.colorScheme.onSurfaceVariant,
                fontWeight: date != null ? FontWeight.w500 : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectFromDate(BuildContext context) async {
    try {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: dateFrom != null
            ? DateTime.parse(dateFrom!)
            : DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: dateTo != null ? DateTime.parse(dateTo!) : DateTime.now(),
        // Hapus locale yang mungkin menyebabkan masalah
        // locale: const Locale('id'),
        builder: (context, child) {
          // Pastikan MaterialLocalizations tersedia
          return Localizations.override(
            context: context,
            locale: const Locale('id', 'ID'),
            child: child!,
          );
        },
      );

      if (picked != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(picked);
        onDateRangeSelected(formattedDate, dateTo);
      }
    } catch (e) {
      // Fallback jika ada error dengan locale
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: dateFrom != null
            ? DateTime.parse(dateFrom!)
            : DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: dateTo != null ? DateTime.parse(dateTo!) : DateTime.now(),
      );

      if (picked != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(picked);
        onDateRangeSelected(formattedDate, dateTo);
      }
    }
  }

  Future<void> _selectToDate(BuildContext context) async {
    try {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: dateTo != null ? DateTime.parse(dateTo!) : DateTime.now(),
        firstDate: dateFrom != null
            ? DateTime.parse(dateFrom!)
            : DateTime(2020),
        lastDate: DateTime.now(),
        // Hapus locale yang mungkin menyebabkan masalah
        // locale: const Locale('id'),
        builder: (context, child) {
          // Pastikan MaterialLocalizations tersedia
          return Localizations.override(
            context: context,
            locale: const Locale('id', 'ID'),
            child: child!,
          );
        },
      );

      if (picked != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(picked);
        onDateRangeSelected(dateFrom, formattedDate);
      }
    } catch (e) {
      // Fallback jika ada error dengan locale
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: dateTo != null ? DateTime.parse(dateTo!) : DateTime.now(),
        firstDate: dateFrom != null
            ? DateTime.parse(dateFrom!)
            : DateTime(2020),
        lastDate: DateTime.now(),
      );

      if (picked != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(picked);
        onDateRangeSelected(dateFrom, formattedDate);
      }
    }
  }
}
