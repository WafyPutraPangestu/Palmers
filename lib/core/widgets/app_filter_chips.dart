import 'package:flutter/material.dart';
import '../../../core/extensions/context_extension.dart';

class AppFilterChips<T> extends StatelessWidget {
  final List<FilterOption<T>> options;
  final T? selectedValue;
  final ValueChanged<T?>? onChanged;
  final Widget? leadingIcon;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;

  const AppFilterChips({
    super.key,
    required this.options,
    this.selectedValue,
    this.onChanged,
    this.leadingIcon,
    this.padding,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget chipRow = Row(
      children: options.map((option) {
        final isSelected = selectedValue == option.value;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: FilterChip(
              avatar: option.icon != null
                  ? Icon(
                      option.icon!,
                      size: 18,
                      color: isSelected
                          ? context.colorScheme.onPrimary
                          : context.colorScheme.onSurfaceVariant,
                    )
                  : null,
              label: Text(
                option.label,
                style: TextStyle(
                  color: isSelected
                      ? context.colorScheme.onPrimary
                      : context.colorScheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              selectedColor: context.colorScheme.primary,
              backgroundColor: context.colorScheme.surface,
              checkmarkColor: context.colorScheme.onPrimary,
              elevation: isSelected ? 4 : 0,
              shadowColor: context.colorScheme.primary.withOpacity(0.3),
              onSelected: (selected) {
                if (selected) {
                  onChanged?.call(option.value);
                }
              },
            ),
          ),
        );
      }).toList(),
    );

    return Row(
      children: [
        if (leadingIcon != null) ...[leadingIcon!, const SizedBox(width: 8)],
        Expanded(
          child: scrollable
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: chipRow,
                )
              : chipRow,
        ),
      ],
    );
  }
}

class FilterOption<T> {
  final String label;
  final T? value;
  final IconData? icon;

  const FilterOption({required this.label, this.value, this.icon});
}
