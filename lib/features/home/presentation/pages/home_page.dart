import 'package:flutter/material.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/features/category/presentation/pages/featured_categories_section_wrapper.dart';
import 'package:palmers/features/products/presentation/widgets/featured_products_section_wrapper.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/core/widgets/app_buttons.dart';
import '../../../../core/extensions/context_extension.dart';
import '../../../../core/theme/app_spacing.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.3, 1.0, curve: Curves.easeOutBack),
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          AppSliverAppBar(
            title: 'Reoncy',
            background: _buildHeaderBackground(context),
            actions: [
              AppIconButton(
                icon: Icons.search,
                tooltip: 'Cari Produk',
                onPressed: () => context.goToProducts(),
              ),
              AppIconButton(
                icon: Icons.notifications_outlined,
                tooltip: 'Notifikasi',
                onPressed: () => context.showWarningSnackBar(
                  'Fitur notifikasi segera hadir',
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildWelcomeBanner(context),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
              child: const FeaturedCategoriesSectionWrapper(),
            ),
          ),

          SliverToBoxAdapter(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeInOut,
              child: const FeaturedProductsSectionWrapper(),
            ),
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _buildQuickActionsSection(context),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.sectionSpacing),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBackground(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.colorScheme.primary,
            context.colorScheme.primary.withOpacity(0.9),
            context.colorScheme.secondary.withOpacity(0.7),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.white.withOpacity(0.15), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -40,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.white.withOpacity(0.1), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            right: 40,
            bottom: 20,
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeBanner(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(AppSpacing.screenPadding),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.colorScheme.primaryContainer,
            context.colorScheme.secondaryContainer,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.primary.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: context.colorScheme.onPrimaryContainer.withOpacity(0.1),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: context.colorScheme.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.borderRadius,
                        ),
                      ),
                      child: Icon(
                        Icons.waving_hand,
                        color: context.colorScheme.primary,
                        size: 24,
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Selamat Datang!',
                        style: context.textTheme.headlineSmall?.copyWith(
                          color: context.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'Temukan berbagai produk berkualitas dengan harga terbaik di Reoncy',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onPrimaryContainer.withOpacity(
                      0.8,
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                AppButton(
                  text: 'Mulai Belanja',
                  icon: Icon(
                    Icons.shopping_bag_outlined,
                    size: 18,
                    color: context.colorScheme.onPrimary,
                  ),
                  onPressed: () => context.goToProducts(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.flash_on,
                color: context.colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Aksi Cepat',
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),

          // First row of quick actions
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  context: context,
                  icon: Icons.category_outlined,
                  title: 'Kategori',
                  subtitle: 'Jelajahi kategori produk',
                  onTap: () => context.goToCategories(),
                  gradient: [
                    context.colorScheme.tertiary.withOpacity(0.1),
                    context.colorScheme.tertiary.withOpacity(0.2),
                  ],
                  iconColor: context.colorScheme.tertiary,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: _buildQuickActionCard(
                  context: context,
                  icon: Icons.shopping_bag_outlined,
                  title: 'Produk',
                  subtitle: 'Lihat semua produk',
                  onTap: () => context.goToProducts(),
                  gradient: [
                    context.colorScheme.secondary.withOpacity(0.1),
                    context.colorScheme.secondary.withOpacity(0.2),
                  ],
                  iconColor: context.colorScheme.secondary,
                ),
              ),
            ],
          ),

          SizedBox(height: AppSpacing.md),

          // Second row of quick actions
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  context: context,
                  icon: Icons.location_on_outlined,
                  title: 'Alamat',
                  subtitle: 'Kelola alamat pengiriman',
                  onTap: () => context.goToAddresses(),
                  gradient: [
                    context.colorScheme.primary.withOpacity(0.1),
                    context.colorScheme.primary.withOpacity(0.2),
                  ],
                  iconColor: context.colorScheme.primary,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: _buildQuickActionCard(
                  context: context,
                  icon: Icons.receipt_long_outlined,
                  title: 'Pesanan',
                  subtitle: 'Lihat riwayat pesanan',
                  onTap: () => context.goToOrders(),
                  gradient: [
                    context.colorScheme.error.withOpacity(0.1),
                    context.colorScheme.error.withOpacity(0.2),
                  ],
                  iconColor: context.colorScheme.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required List<Color> gradient,
    required Color iconColor,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        side: BorderSide(
          color: context.colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
          ),
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.borderRadius,
                      ),
                    ),
                    child: Icon(icon, size: 24, color: iconColor),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
