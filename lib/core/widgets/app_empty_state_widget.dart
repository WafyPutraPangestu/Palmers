import 'package:flutter/material.dart';
import '../../../core/extensions/context_extension.dart';

enum EmptyStateType {
  general,
  search,
  category,
  product,
  cart,
  order,
  filter,
  rating,
}

class AppEmptyStateWidget extends StatelessWidget {
  final EmptyStateType type;
  final String? title;
  final String? message;
  final String? buttonText;
  final VoidCallback? onAction;
  final Widget? customIcon;
  final List<Widget>? additionalActions;
  final bool showActionButton;
  final EdgeInsetsGeometry? padding;
  final double? iconSize;
  final bool isScrollable;
  final Animation<double>? animation;

  const AppEmptyStateWidget({
    super.key,
    required this.type,
    this.title,
    this.message,
    this.buttonText,
    this.onAction,
    this.customIcon,
    this.additionalActions,
    this.showActionButton = true,
    this.padding,
    this.iconSize,
    this.isScrollable = true,
    this.animation,
  });

  factory AppEmptyStateWidget.general({
    String? title,
    String? message,
    VoidCallback? onRefresh,
    String? buttonText,
  }) {
    return AppEmptyStateWidget(
      type: EmptyStateType.general,
      title: title ?? 'Belum Ada Data',
      message: message ?? 'Data belum tersedia saat ini',
      buttonText: buttonText ?? 'Muat Ulang',
      onAction: onRefresh,
    );
  }

  factory AppEmptyStateWidget.search({
    String? query,
    VoidCallback? onClearSearch,
    VoidCallback? onRefresh,
  }) {
    return AppEmptyStateWidget(
      type: EmptyStateType.search,
      title: 'Tidak Ditemukan',
      message: query != null && query.isNotEmpty
          ? 'Tidak ada hasil untuk "$query"'
          : 'Coba ubah kata kunci pencarian Anda',
      buttonText: 'Hapus Pencarian',
      onAction: onClearSearch,
      additionalActions: onRefresh != null
          ? [
              OutlinedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ]
          : null,
    );
  }

  factory AppEmptyStateWidget.category({
    VoidCallback? onRefresh,
    bool hasFilters = false,
  }) {
    return AppEmptyStateWidget(
      type: EmptyStateType.category,
      title: 'Belum Ada Kategori',
      message: hasFilters
          ? 'Tidak ada kategori yang sesuai dengan filter Anda'
          : 'Kategori akan muncul di sini setelah ditambahkan',
      buttonText: 'Muat Ulang',
      onAction: onRefresh,
    );
  }
  factory AppEmptyStateWidget.rating({
    VoidCallback? onRefresh,
    bool hasFilters = false,
  }) {
    return AppEmptyStateWidget(
      type: EmptyStateType.rating,
      title: 'Belum Ada Rating',
      message: hasFilters
          ? 'Tidak ada rating yang sesuai dengan filter Anda'
          : 'Rating akan muncul di sini setelah ditambahkan',
      buttonText: 'Muat Ulang',
      onAction: onRefresh,
    );
  }

  factory AppEmptyStateWidget.product({
    VoidCallback? onRefresh,
    VoidCallback? onBrowseCategories,
    bool hasFilters = false,
  }) {
    return AppEmptyStateWidget(
      type: EmptyStateType.product,
      title: 'Belum Ada Produk',
      message: hasFilters
          ? 'Tidak ada produk yang sesuai dengan filter Anda'
          : 'Produk akan muncul di sini setelah ditambahkan',
      buttonText: 'Jelajahi Kategori',
      onAction: onBrowseCategories,
      additionalActions: onRefresh != null
          ? [
              OutlinedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ]
          : null,
    );
  }

  factory AppEmptyStateWidget.cart({VoidCallback? onBrowseProducts}) {
    return AppEmptyStateWidget(
      type: EmptyStateType.cart,
      title: 'Keranjang Kosong',
      message: 'Tambahkan produk ke keranjang untuk melanjutkan berbelanja',
      buttonText: 'Mulai Belanja',
      onAction: onBrowseProducts,
    );
  }

  factory AppEmptyStateWidget.order({VoidCallback? onBrowseProducts}) {
    return AppEmptyStateWidget(
      type: EmptyStateType.order,
      title: 'Belum Ada Pesanan',
      message: 'Pesanan Anda akan muncul di sini setelah melakukan pembelian',
      buttonText: 'Mulai Belanja',
      onAction: onBrowseProducts,
    );
  }

  factory AppEmptyStateWidget.filter({
    VoidCallback? onClearFilters,
    VoidCallback? onRefresh,
  }) {
    return AppEmptyStateWidget(
      type: EmptyStateType.filter,
      title: 'Tidak Ada Hasil',
      message: 'Tidak ada data yang sesuai dengan filter yang dipilih',
      buttonText: 'Hapus Filter',
      onAction: onClearFilters,
      additionalActions: onRefresh != null
          ? [
              OutlinedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ]
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIcon(context),
        const SizedBox(height: 24),
        _buildTitle(context),
        const SizedBox(height: 12),
        _buildMessage(context),
        const SizedBox(height: 32),
        _buildActions(context),
      ],
    );

    if (animation != null) {
      content = AnimatedBuilder(
        animation: animation!,
        builder: (context, child) {
          return Transform.scale(
            scale: animation!.value,
            child: Opacity(opacity: animation!.value, child: child),
          );
        },
        child: content,
      );
    }

    Widget container = Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(24),
      child: content,
    );

    if (isScrollable) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: container,
      );
    }

    return container;
  }

  Widget _buildIcon(BuildContext context) {
    final Widget icon = customIcon ?? _getDefaultIcon(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _getIconBackgroundColor(context),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _getIconColor(context).withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: icon,
    );
  }

  Widget _buildTitle(BuildContext context) {
    final displayTitle = title ?? _getDefaultTitle();

    return Text(
      displayTitle,
      style: context.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: context.colorScheme.onSurface,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage(BuildContext context) {
    final displayMessage = message ?? _getDefaultMessage();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        displayMessage,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final List<Widget> actions = [];

    if (showActionButton && onAction != null) {
      actions.add(
        FilledButton.icon(
          onPressed: onAction,
          icon: _getActionIcon(),
          label: Text(buttonText ?? 'Aksi'),
          style: FilledButton.styleFrom(
            backgroundColor: _getButtonColor(context),
            foregroundColor: context.colorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      );
    }

    if (additionalActions?.isNotEmpty == true) {
      if (actions.isNotEmpty) actions.add(const SizedBox(height: 12));
      actions.addAll(additionalActions!);
    }

    if (actions.isEmpty) return const SizedBox.shrink();

    return Column(mainAxisSize: MainAxisSize.min, children: actions);
  }

  Widget _getDefaultIcon(BuildContext context) {
    final IconData iconData = _getIconData();
    return Icon(iconData, size: iconSize ?? 64, color: _getIconColor(context));
  }

  IconData _getIconData() {
    switch (type) {
      case EmptyStateType.search:
        return Icons.search_off_rounded;
      case EmptyStateType.category:
        return Icons.category_outlined;
      case EmptyStateType.product:
        return Icons.inventory_2_outlined;
      case EmptyStateType.cart:
        return Icons.shopping_cart_outlined;
      case EmptyStateType.order:
        return Icons.receipt_long_outlined;
      case EmptyStateType.filter:
        return Icons.filter_alt_off_outlined;
      default:
        return Icons.inbox_outlined;
    }
  }

  Icon _getActionIcon() {
    switch (type) {
      case EmptyStateType.search:
        return const Icon(Icons.clear);
      case EmptyStateType.category:
      case EmptyStateType.general:
        return const Icon(Icons.refresh);
      case EmptyStateType.product:
      case EmptyStateType.cart:
      case EmptyStateType.order:
        return const Icon(Icons.shopping_bag_outlined);
      case EmptyStateType.filter:
        return const Icon(Icons.clear_all);
      case EmptyStateType.rating:
        return const Icon(Icons.rate_review_outlined);
      default:
        return const Icon(Icons.refresh);
    }
  }

  Color _getIconColor(BuildContext context) {
    switch (type) {
      case EmptyStateType.search:
        return Colors.orange;
      case EmptyStateType.cart:
        return Colors.green;
      case EmptyStateType.order:
        return Colors.blue;
      default:
        return context.colorScheme.primary;
    }
  }

  Color _getIconBackgroundColor(BuildContext context) {
    return _getIconColor(context).withOpacity(0.1);
  }

  Color _getButtonColor(BuildContext context) {
    return _getIconColor(context);
  }

  String _getDefaultTitle() {
    switch (type) {
      case EmptyStateType.search:
        return 'Tidak Ditemukan';
      case EmptyStateType.category:
        return 'Belum Ada Kategori';
      case EmptyStateType.product:
        return 'Belum Ada Produk';
      case EmptyStateType.cart:
        return 'Keranjang Kosong';
      case EmptyStateType.order:
        return 'Belum Ada Pesanan';
      case EmptyStateType.filter:
        return 'Tidak Ada Hasil';
      default:
        return 'Belum Ada Data';
    }
  }

  String _getDefaultMessage() {
    switch (type) {
      case EmptyStateType.search:
        return 'Coba ubah kata kunci pencarian Anda';
      case EmptyStateType.category:
        return 'Kategori akan muncul di sini setelah ditambahkan';
      case EmptyStateType.product:
        return 'Produk akan muncul di sini setelah ditambahkan';
      case EmptyStateType.cart:
        return 'Tambahkan produk ke keranjang untuk melanjutkan berbelanja';
      case EmptyStateType.order:
        return 'Pesanan Anda akan muncul di sini setelah melakukan pembelian';
      case EmptyStateType.filter:
        return 'Tidak ada data yang sesuai dengan filter yang dipilih';
      default:
        return 'Data belum tersedia saat ini';
    }
  }
}

class SliverAppEmptyStateWidget extends StatelessWidget {
  final AppEmptyStateWidget emptyStateWidget;
  final bool fillRemaining;

  const SliverAppEmptyStateWidget({
    super.key,
    required this.emptyStateWidget,
    this.fillRemaining = true,
  });

  @override
  Widget build(BuildContext context) {
    if (fillRemaining) {
      return SliverFillRemaining(hasScrollBody: false, child: emptyStateWidget);
    }
    return SliverToBoxAdapter(child: emptyStateWidget);
  }
}

extension AppEmptyStateWidgetExtension on AppEmptyStateWidget {
  SliverAppEmptyStateWidget toSliver({bool fillRemaining = true}) {
    return SliverAppEmptyStateWidget(
      emptyStateWidget: this,
      fillRemaining: fillRemaining,
    );
  }
}
