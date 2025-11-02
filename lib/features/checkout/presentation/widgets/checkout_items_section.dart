import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/theme/app_spacing.dart';
import '../../domain/entities/checkout_entity.dart';
import 'checkout_item_card.dart';

class CheckoutItemsSection extends StatelessWidget {
  final List<CheckoutItemEntity> items;

  const CheckoutItemsSection({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return AnimatedContainer(
          duration: Duration(milliseconds: 200 + (index * 50)),
          curve: Curves.easeOutBack,
          margin: context.horizontalPadding,
          child: CheckoutItemCard(item: item),
        );
      },
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.sm),
    );
  }
}
