import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';

class AdminOrderExportDialog extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final Function(Map<String, dynamic>) onExport;

  const AdminOrderExportDialog({
    super.key,
    required this.currentFilters,
    required this.onExport,
  });

  @override
  State<AdminOrderExportDialog> createState() => _AdminOrderExportDialogState();
}

class _AdminOrderExportDialogState extends State<AdminOrderExportDialog> {
  bool _useCurrentFilters = true;
  bool _includeCustomerInfo = true;
  bool _includePaymentInfo = true;
  bool _includeItemDetails = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.file_download,
              color: context.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          const Text('Export Data Pesanan'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih opsi export yang diinginkan:',
            style: context.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),

          // Filter options
          CheckboxListTile(
            title: const Text('Gunakan filter saat ini'),
            subtitle: widget.currentFilters.isNotEmpty
                ? Text('${widget.currentFilters.length} filter aktif')
                : const Text('Tidak ada filter'),
            value: _useCurrentFilters,
            onChanged: (value) => setState(() => _useCurrentFilters = value!),
            controlAffinity: ListTileControlAffinity.leading,
          ),

          const Divider(),

          // Include options
          Text(
            'Data yang disertakan:',
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),

          CheckboxListTile(
            title: const Text('Info Customer'),
            value: _includeCustomerInfo,
            onChanged: (value) => setState(() => _includeCustomerInfo = value!),
            controlAffinity: ListTileControlAffinity.leading,
          ),

          CheckboxListTile(
            title: const Text('Info Pembayaran'),
            value: _includePaymentInfo,
            onChanged: (value) => setState(() => _includePaymentInfo = value!),
            controlAffinity: ListTileControlAffinity.leading,
          ),

          CheckboxListTile(
            title: const Text('Detail Item'),
            value: _includeItemDetails,
            onChanged: (value) => setState(() => _includeItemDetails = value!),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Batal',
            style: TextStyle(color: context.colorScheme.onSurfaceVariant),
          ),
        ),
        FilledButton.icon(
          onPressed: _handleExport,
          icon: const Icon(Icons.file_download),
          label: const Text('Export PDF'),
        ),
      ],
    );
  }

  void _handleExport() {
    final exportFilters = <String, dynamic>{
      if (_useCurrentFilters) ...widget.currentFilters,
      'options': {
        'include_customer_info': _includeCustomerInfo,
        'include_payment_info': _includePaymentInfo,
        'include_item_details': _includeItemDetails,
      },
    };

    widget.onExport(exportFilters);
    Navigator.pop(context);
  }
}
