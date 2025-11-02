import 'package:flutter/material.dart';
import '../../domain/entities/checkout_entity.dart';
import 'checkout_item_card.dart';

class CheckoutItemsSection extends StatelessWidget {
  final List<CheckoutItemEntity> items;

  const CheckoutItemsSection({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: CheckoutItemCard(item: item),
        );
      },
    );
  }
}
