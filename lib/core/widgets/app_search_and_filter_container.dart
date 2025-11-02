import 'package:flutter/material.dart';
import '../../../core/extensions/context_extension.dart';

class AppSearchAndFilterContainer extends StatelessWidget {
  final bool isVisible;
  final Animation<Offset>? slideAnimation;
  final Widget searchField;
  final Widget? filterSection;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const AppSearchAndFilterContainer({
    super.key,
    required this.isVisible,
    required this.searchField,
    this.slideAnimation,
    this.filterSection,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      margin: margin ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: Column(
          children: [
            searchField,
            if (filterSection != null) ...[
              const SizedBox(height: 16),
              filterSection!,
            ],
          ],
        ),
      ),
    );

    if (slideAnimation != null) {
      content = SlideTransition(position: slideAnimation!, child: content);
    }

    return SliverToBoxAdapter(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: isVisible ? null : 0,
        curve: Curves.easeInOut,
        child: content,
      ),
    );
  }
}
