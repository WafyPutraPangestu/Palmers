import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/widgets/app_animated_sliver_list.dart';
import 'package:palmers/core/widgets/app_empty_state_widget.dart';
import 'package:palmers/core/widgets/app_search_and_filter_container.dart';
import 'package:palmers/core/widgets/app_search_bar.dart';
import 'package:palmers/core/widgets/app_sliver_app_bar.dart';
import 'package:palmers/core/widgets/app_filter_chips.dart';
import 'package:palmers/features/admin/presentation/widgets/category/admin_category_list_item.dart';
import 'package:palmers/features/admin/presentation/widgets/category/admin_category_list_skeleton.dart';
import 'package:palmers/features/category/presentation/bloc/category_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/category_event.dart';
import 'package:palmers/features/category/presentation/bloc/category_state.dart';
import 'dart:async';

class AdminCategoryListPage extends StatefulWidget {
  const AdminCategoryListPage({super.key});

  @override
  State<AdminCategoryListPage> createState() => _AdminCategoryListPageState();
}

class _AdminCategoryListPageState extends State<AdminCategoryListPage>
    with TickerProviderStateMixin, ErrorHandlerMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _debounce;
  bool _isSearchVisible = false;
  bool? _hasProductsFilter;

  // Filter options untuk admin
  static final List<FilterOption<bool?>> _filterOptions = [
    FilterOption(label: 'Semua', value: null, icon: Icons.apps),
    FilterOption(label: 'Ada Produk', value: true, icon: Icons.inventory_2),
    FilterOption(
      label: 'Kosong',
      value: false,
      icon: Icons.inventory_2_outlined,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeAnimations();

    context.read<CategoryBloc>().add(const LoadCategoriesEvent(refresh: true));
    _fadeController.forward();
    _slideController.forward();
  }

  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.elasticOut),
        );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<CategoryBloc>().add(LoadMoreCategoriesEvent());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _onSearch(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<CategoryBloc>().add(
        LoadCategoriesEvent(
          refresh: true,
          search: query.isEmpty ? null : query,
          hasProducts: _hasProductsFilter,
        ),
      );
    });
  }

  void _onFilterChanged(bool? hasProducts) {
    setState(() {
      _hasProductsFilter = hasProducts;
    });
    context.read<CategoryBloc>().add(
      LoadCategoriesEvent(
        refresh: true,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        hasProducts: hasProducts,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          AppSliverAppBar(
            title: 'Kelola Kategori',
            titleAnimation: _fadeAnimation,
            actions: [
              IconButton(
                icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                onPressed: _toggleSearch,
                tooltip: _isSearchVisible ? 'Tutup Pencarian' : 'Cari Kategori',
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.add,
                      color: context.colorScheme.primary,
                      size: 20,
                    ),
                  ),
                  onPressed: () => context.goToAdminCategoryUpsert(),
                  tooltip: 'Tambah Kategori',
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),

          // Search and Filter Container
          AppSearchAndFilterContainer(
            isVisible: _isSearchVisible,
            slideAnimation: _slideAnimation,
            searchField: AppSearchBar(
              controller: _searchController,
              hintText: 'Cari kategori untuk dikelola...',
              onChanged: _onSearch,
              onClear: () => _onSearch(''),
            ),
            filterSection: AppFilterChips<bool?>(
              options: _filterOptions,
              selectedValue: _hasProductsFilter,
              onChanged: _onFilterChanged,
              leadingIcon: Icon(
                Icons.filter_list,
                size: 20,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),

          _buildCategoryContent(),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildCategoryContent() {
    return BlocConsumer<CategoryBloc, CategoryState>(
      listener: (context, state) {
        if (state is CategoryErrorState) {
          if (state.errorType == CategoryStateType.loadMore) {
            context.showErrorSnackBar('Gagal memuat data selanjutnya');
          } else if (state.errorType == CategoryStateType.delete) {
            context.showErrorSnackBar(state.message);
          }
        } else if (state is CategoryActionSuccessState &&
            state.actionType == CategoryActionType.delete) {
          context.showSuccessSnackBar(state.message);
        }
      },
      builder: (context, state) {
        return switch (state) {
          CategoryInitialState() => const AdminCategoryListSkeleton(),
          CategoryLoadingState() => _buildLoadingContent(state),
          CategoryLoadedState() => _buildLoadedContent(state),
          CategoryErrorState() => _buildErrorContent(state),
          CategoryActionSuccessState() => const AdminCategoryListSkeleton(),
          _ => const AdminCategoryListSkeleton(),
        };
      },
    );
  }

  Widget _buildLoadingContent(CategoryLoadingState state) {
    if (state.type == CategoryStateType.delete) {
      return _buildLoadedContentFromPreviousState();
    }
    return const AdminCategoryListSkeleton();
  }

  Widget _buildLoadedContentFromPreviousState() {
    return const AdminCategoryListSkeleton();
  }

  Widget _buildLoadedContent(CategoryLoadedState state) {
    if (state.categories.isEmpty) {
      return _buildEmptyState().toSliver();
    }

    return AppAnimatedSliverList(
      items: state.categories,
      isLoading: state.isLoadingMore,
      skeletonBuilder: () => const _AdminCategoryListItemSkeleton(),
      skeletonCount: 3,
      itemBuilder: (category, index) => AdminCategoryListItem(
        category: category,
        onEdit: () => context.goToAdminCategoryUpsert(categoryId: category.id),
        onDelete: () => _deleteCategory(category.id),
      ),
    );
  }

  AppEmptyStateWidget _buildEmptyState() {
    final String? searchQuery = _searchController.text.isEmpty
        ? null
        : _searchController.text;
    final bool hasActiveFilters = _hasProductsFilter != null;

    if (searchQuery != null) {
      return AppEmptyStateWidget.search(
        query: searchQuery,
        onClearSearch: () {
          _searchController.clear();
          _onSearch('');
        },
        onRefresh: _refreshCategories,
      );
    } else if (hasActiveFilters) {
      return AppEmptyStateWidget.filter(
        onClearFilters: () {
          setState(() {
            _hasProductsFilter = null;
          });
          context.read<CategoryBloc>().add(
            const LoadCategoriesEvent(refresh: true),
          );
        },
        onRefresh: _refreshCategories,
      );
    } else {
      return AppEmptyStateWidget(
        type: EmptyStateType.general,
        title: 'Belum Ada Kategori',
        message: 'Tambahkan kategori baru untuk memulai mengelola produk Anda.',
        buttonText: 'Tambah Kategori',
        onAction: () => context.goToAdminCategoryUpsert(),
        customIcon: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.category_outlined,
            size: 48,
            color: context.colorScheme.primary,
          ),
        ),
      );
    }
  }

  Widget _buildErrorContent(CategoryErrorState state) {
    if (state.existingCategories?.isNotEmpty == true) {
      final categories = state.existingCategories!;

      return SliverMainAxisGroup(
        slivers: [
          AppAnimatedSliverList(
            items: categories,
            itemBuilder: (category, index) => AdminCategoryListItem(
              category: category,
              onEdit: () =>
                  context.goToAdminCategoryUpsert(categoryId: category.id),
              onDelete: () => _deleteCategory(category.id),
            ),
          ),
          if (state.errorType == CategoryStateType.loadMore)
            SliverToBoxAdapter(
              child: buildLoadMoreErrorFooter(
                context,
                state.message,
                onRetry: () =>
                    context.read<CategoryBloc>().add(LoadMoreCategoriesEvent()),
              ),
            ),
        ],
      );
    }

    return getErrorSliverFromMessage(
      state.message,
      onRetry: _refreshCategories,
      showBackButton: false,
    );
  }

  Widget _buildFloatingActionButton() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        final shouldShowAddButton = !_isSearchVisible;

        if (shouldShowAddButton) {
          return FloatingActionButton.extended(
            onPressed: () => context.goToAdminCategoryUpsert(),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Kategori'),
            backgroundColor: context.colorScheme.primary,
            foregroundColor: context.colorScheme.onPrimary,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _deleteCategory(int categoryId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.warning_outlined, color: Colors.red.shade600),
            ),
            const SizedBox(width: 12),
            const Text('Hapus Kategori'),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin menghapus kategori ini? Aksi ini tidak dapat dibatalkan dan akan mempengaruhi semua produk dalam kategori.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<CategoryBloc>().add(DeleteCategoryEvent(categoryId));
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        _onSearch('');
      }
    });
  }

  void _refreshCategories() {
    context.read<CategoryBloc>().add(const RefreshCategoriesEvent());
  }
}

// Skeleton item yang dapat diakses dari luar
class _AdminCategoryListItemSkeleton extends StatelessWidget {
  const _AdminCategoryListItemSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorScheme.outline.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 20,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 120,
                  height: 14,
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
