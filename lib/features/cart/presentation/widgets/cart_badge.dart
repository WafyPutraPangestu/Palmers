// features/cart/presentation/widgets/cart_badge_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_event.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_state.dart';

class CartBadgeWidget extends StatefulWidget {
  final VoidCallback? onTap;
  final Color? iconColor;
  final double? iconSize;

  const CartBadgeWidget({
    super.key,
    this.onTap,
    this.iconColor,
    this.iconSize = 24,
  });

  @override
  State<CartBadgeWidget> createState() => _CartBadgeWidgetState();
}

class _CartBadgeWidgetState extends State<CartBadgeWidget> {
  @override
  void initState() {
    super.initState();
    // Load cart summary when widget is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartSummaryBloc>().add(const LoadCartSummaryEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartSummaryBloc, CartSummaryState>(
      builder: (context, state) {
        int itemCount = 0;

        if (state is CartSummaryLoadedState) {
          itemCount = state.summary.totalItems;
        }

        return InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Stack(
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  color: widget.iconColor ?? context.colorScheme.onSurface,
                  size: widget.iconSize,
                ),
                if (itemCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: context.colorScheme.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        itemCount > 99 ? '99+' : itemCount.toString(),
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colorScheme.onError,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Contoh penggunaan di AppBar
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Palmers'),
      actions: [
        // Search button
        IconButton(
          onPressed: () {
            // Navigate to search
          },
          icon: const Icon(Icons.search),
        ),

        // Cart badge
        CartBadgeWidget(
          onTap: () {
            Navigator.pushNamed(context, '/cart');
          },
        ),

        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
