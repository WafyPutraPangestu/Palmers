import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_event.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_state.dart';
import 'package:palmers/features/products/domain/entities/product_detail_entity.dart';
import 'package:palmers/features/products/presentation/widgets/product_card.dart';
import 'package:palmers/features/rating/domain/entities/rating_entity.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/product_detail_bloc.dart';
import '../bloc/product_detail_event.dart';
import '../bloc/product_detail_state.dart';

class ProductDetailPage extends StatefulWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final PageController _imagePageController = PageController();
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late ProductDetailBloc _productDetailBloc;
  int _currentImageIndex = 0;
  int _quantity = 1;
  bool _isAddingToCart = false;

  @override
  void initState() {
    super.initState();

    _productDetailBloc = getIt<ProductDetailBloc>();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutBack),
        );

    _productDetailBloc.add(LoadProductDetailEvent(slug: widget.productId));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _productDetailBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _productDetailBloc,
      child: Scaffold(
        backgroundColor: context.colorScheme.surface,
        body: BlocListener<CartItemsBloc, CartItemsState>(
          listener: (context, state) {
            if (state is CartItemsOperationErrorState) {
              setState(() => _isAddingToCart = false);
              context.showErrorSnackBar('Gagal menambahkan ke keranjang');
            } else if (state is CartItemsLoadedState && _isAddingToCart) {
              setState(() => _isAddingToCart = false);
              context.showSuccessSnackBar('Berhasil ditambahkan ke keranjang');
            }
          },
          child: BlocBuilder<ProductDetailBloc, ProductDetailState>(
            builder: (context, state) {
              if (state is ProductDetailLoadingState) {
                return _buildLoadingState();
              }

              if (state is ProductDetailLoadedState) {
                return _buildLoadedState(state);
              }

              if (state is ProductDetailErrorState) {
                return _buildErrorScaffold(state);
              }

              return _buildLoadingState();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScaffold(ProductDetailErrorState state) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: context.colorScheme.surface,
        elevation: 0,
      ),
      body: getErrorWidgetFromMessage(
        state.message,
        onRetry: () {
          _productDetailBloc.add(
            RefreshProductDetailEvent(slug: widget.productId),
          );
        },
        onBack: () => Navigator.of(context).pop(),
        showBackButton: true,
      ),
    );
  }

  Widget _buildLoadingState() {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBarSkeleton(),
        _buildProductInfoSkeleton(),
        _buildRelatedProductsSkeleton(),
      ],
    );
  }

  Widget _buildLoadedState(ProductDetailLoadedState state) {
    final product = state.product;

    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(product),
        _buildProductInfo(product),
        SliverToBoxAdapter(child: _buildRatingSection(product)),
        _buildRelatedProducts(state),
      ],
    );
  }

  Widget _buildSliverAppBar(ProductDetailEntity product) {
    return SliverAppBar(
      expandedHeight: 400,
      floating: false,
      pinned: true,
      backgroundColor: context.colorScheme.surface,
      foregroundColor: context.colorScheme.onSurface,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (product.images.isNotEmpty)
              PageView.builder(
                controller: _imagePageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentImageIndex = index;
                  });
                },
                itemCount: product.images.length,
                itemBuilder: (context, index) {
                  final image = product.images[index];
                  return CachedNetworkImage(
                    imageUrl: image.url,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => _buildImagePlaceholder(),
                    errorWidget: (context, url, error) =>
                        _buildImagePlaceholder(),
                  );
                },
              )
            else
              _buildImagePlaceholder(),

            if (product.hasDiscount)
              Positioned(
                top: 60,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '-${product.discountPercentage.toStringAsFixed(0)}%',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            if (product.images.length > 1)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: product.images.asMap().entries.map((entry) {
                    return Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentImageIndex == entry.key
                            ? Colors.white
                            : Colors.white.withOpacity(0.4),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.favorite_border),
          onPressed: () {
            context.showSuccessSnackBar('Fitur favorit akan segera hadir');
          },
          tooltip: 'Tambah ke Favorit',
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () {
            context.showSuccessSnackBar('Fitur berbagi akan segera hadir');
          },
          tooltip: 'Bagikan Produk',
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.colorScheme.primary.withOpacity(0.3),
            context.colorScheme.secondary.withOpacity(0.3),
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: context.colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBarSkeleton() {
    return SliverAppBar(
      expandedHeight: 400,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                context.colorScheme.surfaceContainerHighest,
                context.colorScheme.surfaceContainer,
              ],
            ),
          ),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget _buildProductInfo(ProductDetailEntity product) {
    return SliverToBoxAdapter(
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (product.category != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: context.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          product.category!.name,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        if (product.hasDiscount) ...[
                          Text(
                            _formatPrice(product.price),
                            style: context.textTheme.titleMedium?.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          _formatPrice(product.finalPrice),
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: product.hasDiscount
                                ? Colors.red
                                : context.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoChip(
                            icon: Icons.inventory_2_outlined,
                            label: 'Stok',
                            value: product.isInStock
                                ? '${product.stock} tersedia'
                                : 'Habis',
                            color: product.isInStock
                                ? context.colorScheme.primary
                                : context.colorScheme.error,
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (product.averageRating > 0)
                          Expanded(
                            child: _buildInfoChip(
                              icon: Icons.star,
                              label: 'Rating',
                              value:
                                  '${product.averageRating.toStringAsFixed(1)} (${product.ratingCount})',
                              color: Colors.orange,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (product.isInStock) ...[
                      Text(
                        'Kuantitas',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildQuantitySelector(product),
                      const SizedBox(height: 20),
                    ],

                    if (product.description != null &&
                        product.description!.isNotEmpty) ...[
                      Text(
                        'Deskripsi',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description!,
                        style: context.textTheme.bodyMedium?.copyWith(
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    _buildActionButtons(product),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuantitySelector(ProductDetailEntity product) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: context.colorScheme.outline),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
            icon: const Icon(Icons.remove),
            style: IconButton.styleFrom(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(color: context.colorScheme.outline),
              ),
            ),
            child: Text(
              '$_quantity',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: _quantity < product.stock
                ? () => setState(() => _quantity++)
                : null,
            icon: const Icon(Icons.add),
            style: IconButton.styleFrom(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ProductDetailEntity product) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: product.isInStock && !_isAddingToCart
                ? () => _addToCart(product)
                : null,
            icon: _isAddingToCart
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.colorScheme.primary,
                    ),
                  )
                : const Icon(Icons.shopping_cart_outlined),
            label: Text(_isAddingToCart ? 'Menambah...' : 'Keranjang'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        // const SizedBox(width: 12),
        // Expanded(
        //   child: ElevatedButton.icon(
        //     onPressed: product.isInStock
        //         ? () {
        //             _addToCart(product, buyNow: true);
        //           }
        //         : null,
        //     icon: const Icon(Icons.flash_on),
        //     label: const Text('Beli Sekarang'),
        //     style: ElevatedButton.styleFrom(
        //       padding: const EdgeInsets.symmetric(vertical: 12),
        //       shape: RoundedRectangleBorder(
        //         borderRadius: BorderRadius.circular(12),
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  void _addToCart(ProductDetailEntity product, {bool buyNow = false}) {
    if (_isAddingToCart) return;

    setState(() => _isAddingToCart = true);

    context.read<CartItemsBloc>().add(
      AddToCartEvent(productId: product.id, quantity: _quantity),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: context.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedProducts(ProductDetailLoadedState state) {
    if (state.relatedProducts.isEmpty && !state.isLoadingRelated) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Produk Terkait',
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (state.isLoadingRelated)
            SizedBox(
              height: 280,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                itemBuilder: (context, index) {
                  return Container(
                    width: 160,
                    margin: const EdgeInsets.only(right: 12),
                    child: Card(
                      child: Column(
                        children: [
                          Container(
                            height: 140,
                            color: context.colorScheme.surfaceContainerHighest,
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                children: [
                                  Container(
                                    height: 12,
                                    color: context
                                        .colorScheme
                                        .surfaceContainerHighest,
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    height: 12,
                                    width: 80,
                                    color: context
                                        .colorScheme
                                        .surfaceContainerHighest,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          else
            SizedBox(
              height: 360,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: state.relatedProducts.length,
                itemBuilder: (context, index) {
                  final product = state.relatedProducts[index];
                  return Container(
                    width: 160,
                    margin: const EdgeInsets.only(right: 12),
                    child: ProductCard(
                      product: product,
                      showCategory: false,
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProductDetailPage(productId: product.slug),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildProductInfoSkeleton() {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 24,
              width: double.infinity,
              color: context.colorScheme.surfaceContainerHighest,
            ),
            const SizedBox(height: 16),
            Container(
              height: 16,
              width: 100,
              color: context.colorScheme.surfaceContainerHighest,
            ),
            const SizedBox(height: 16),
            Container(
              height: 32,
              width: 120,
              color: context.colorScheme.surfaceContainerHighest,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 60,
                    color: context.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 60,
                    color: context.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedProductsSkeleton() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              height: 20,
              width: 120,
              color: context.colorScheme.surfaceContainerHighest,
            ),
          ),
          SizedBox(
            height: 280,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (context, index) {
                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12),
                  child: Card(
                    child: Column(
                      children: [
                        Container(
                          height: 140,
                          color: context.colorScheme.surfaceContainerHighest,
                        ),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                Container(
                                  height: 12,
                                  color: context
                                      .colorScheme
                                      .surfaceContainerHighest,
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  height: 12,
                                  width: 80,
                                  color: context
                                      .colorScheme
                                      .surfaceContainerHighest,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingSection(ProductDetailEntity product) {
    if (product.ratings.isEmpty && product.averageRating == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Rating
          Row(
            children: [
              Text(
                'Ulasan',
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (product.ratings.length > 1)
                TextButton(
                  onPressed: () {
                    context.goToProductRatings(
                      productId: product.id,
                      productName: product.name,
                    );
                  },
                  child: const Text('Lihat Semua'),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Rating Summary
          if (product.averageRating > 0) ...[
            Row(
              children: [
                Icon(Icons.star, color: Colors.orange, size: 24),
                const SizedBox(width: 8),
                Text(
                  product.averageRating.toStringAsFixed(1),
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${product.ratingCount} ulasan)',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
          ],

          // Individual Ratings
          if (product.ratings.isNotEmpty) ...[
            Text(
              'Ulasan Terbaru',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...product.ratings
                .take(3)
                .map((rating) => _buildRatingItem(rating)),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingItem(RatingEntity rating) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: context.colorScheme.primaryContainer,
                child:
                    rating.user != null &&
                        rating.user!.profile?.avatarUrl != null
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: rating.user!.profile!.avatarUrl!,
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Icon(
                            Icons.person,
                            size: 16,
                            color: context.colorScheme.onPrimaryContainer,
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.person,
                            size: 16,
                            color: context.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      )
                    : Icon(
                        Icons.person,
                        size: 16,
                        color: context.colorScheme.onPrimaryContainer,
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rating.user?.name ?? 'Pengguna Anonim',
                      style: context.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              // Rating stars
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < rating.rating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                    size: 16,
                  );
                }),
              ),

              const Spacer(),
              // Date
              Text(
                _formatRatingDate(rating.createdAt),
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),

          // Review text
          if (rating.review != null && rating.review!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              rating.review!,
              style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],

          // Rating images (if any)
          if (rating.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: rating.images.length,
                itemBuilder: (context, index) {
                  final image = rating.images[index];
                  return Container(
                    width: 80,
                    height: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: context.colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: image.url,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: context.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.image_outlined,
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: context.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatRatingDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} hari lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit lalu';
    } else {
      return 'Baru saja';
    }
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return 'Rp ${(price / 1000000).toStringAsFixed(price % 1000000 == 0 ? 0 : 1)}jt';
    } else if (price >= 1000) {
      return 'Rp ${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 0)}rb';
    } else {
      return 'Rp ${price.toStringAsFixed(0)}';
    }
  }
}
