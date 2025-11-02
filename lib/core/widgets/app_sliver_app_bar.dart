import 'package:flutter/material.dart';
import '../../../core/extensions/context_extension.dart';

class AppSliverAppBar extends StatelessWidget {
  final String title;
  final double? expandedHeight;
  final Widget? background;
  final List<Widget>? actions;
  final bool pinned;
  final bool floating;
  final Animation<double>? titleAnimation;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool automaticallyImplyLeading;

  const AppSliverAppBar({
    super.key,
    required this.title,
    this.expandedHeight,
    this.background,
    this.actions,
    this.pinned = true,
    this.floating = true,
    this.titleAnimation,
    this.backgroundColor,
    this.foregroundColor,
    this.automaticallyImplyLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      expandedHeight: expandedHeight ?? 120,
      floating: floating,
      pinned: pinned,
      elevation: 0,
      backgroundColor: backgroundColor ?? context.colorScheme.primary,
      foregroundColor: foregroundColor ?? context.colorScheme.onPrimary,
      flexibleSpace: FlexibleSpaceBar(
        title: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: automaticallyImplyLeading ? 0 : 16,
          ),
          child: titleAnimation != null
              ? FadeTransition(
                  opacity: titleAnimation!,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                )
              : Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
        background: background ?? _buildDefaultBackground(context),
      ),
      actions: actions,
    );
  }

  Widget _buildDefaultBackground(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            backgroundColor ?? context.colorScheme.primary,
            (backgroundColor ?? context.colorScheme.primary).withOpacity(0.8),
            context.colorScheme.secondary.withOpacity(0.6),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -30,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
