import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/router/app_router.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_detail_event.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_detail_state.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_event.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_upsert_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_upsert_event.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_upsert_state.dart';
import 'package:palmers/features/admin/presentation/widgets/product/product_form.dart';
import 'package:palmers/features/admin/presentation/widgets/product/product_form_loading.dart';

class AdminProductUpsertPage extends StatefulWidget {
  final String? productId;

  const AdminProductUpsertPage({super.key, this.productId});

  @override
  State<AdminProductUpsertPage> createState() => _AdminProductUpsertPageState();
}

class _AdminProductUpsertPageState extends State<AdminProductUpsertPage>
    with ErrorHandlerMixin {
  bool get isEditing => widget.productId != null;
  final GlobalKey<ProductFormState> _formKey = GlobalKey<ProductFormState>();

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      context.read<AdminProductDetailBloc>().add(
        LoadProductDetailEvent(id: widget.productId!),
      );
    }
  }

  void _handleValidationError(AdminProductUpsertValidationErrorState state) {
    _formKey.currentState?.handleValidationError(state.errors);
  }

  void _handleGeneralError(String message) {
    _formKey.currentState?.handleGeneralError(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Produk' : 'Tambah Produk'),
        backgroundColor: context.colorScheme.primary,
        foregroundColor: context.colorScheme.onPrimary,
        elevation: 0,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<AdminProductUpsertBloc, AdminProductUpsertState>(
            listener: (context, state) {
              if (state is AdminProductUpsertSuccessState) {
                context.showSuccessSnackBar(state.message);
                context.read<AdminProductBloc>().add(
                  const LoadAdminProductsEvent(refresh: true),
                );
                NavigationHelper.pop();
              } else if (state is AdminProductUpsertValidationErrorState) {
                // Handle validation error
                _handleValidationError(state);
              } else if (state is AdminProductUpsertErrorState) {
                // Handle general error
                _handleGeneralError(state.message);
              }
            },
          ),
        ],
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (!isEditing) {
      return BlocBuilder<AdminProductUpsertBloc, AdminProductUpsertState>(
        builder: (context, upsertState) {
          final bool isLoading =
              upsertState is AdminProductUpsertLoadingState &&
              (upsertState.type == AdminProductUpsertStateType.create);

          return ProductForm(
            key: _formKey,
            onSubmit: (productData, imagePaths) {
              // Clear errors before submitting
              _formKey.currentState?.handleValidationError(null);
              _formKey.currentState?.handleGeneralError('');

              context.read<AdminProductUpsertBloc>().add(
                CreateProductEvent(
                  productData: productData,
                  imagePaths: imagePaths,
                ),
              );
            },
            isLoading: isLoading,
          );
        },
      );
    }

    return BlocBuilder<AdminProductDetailBloc, AdminProductDetailState>(
      builder: (context, state) {
        return switch (state) {
          AdminProductDetailInitialState() => const ProductFormLoading(),
          AdminProductDetailLoadingState() => const ProductFormLoading(),
          AdminProductDetailLoadedState() =>
            BlocBuilder<AdminProductUpsertBloc, AdminProductUpsertState>(
              builder: (context, upsertState) {
                final bool isLoading =
                    upsertState is AdminProductUpsertLoadingState &&
                    (upsertState.type == AdminProductUpsertStateType.update);

                return ProductForm(
                  key: _formKey,
                  initialData: _mapProductDetailToFormData(state.productDetail),
                  onSubmit: (productData, imagePaths) {
                    // Clear errors before submitting
                    _formKey.currentState?.handleValidationError(null);
                    _formKey.currentState?.handleGeneralError('');

                    context.read<AdminProductUpsertBloc>().add(
                      UpdateProductEvent(
                        id: widget.productId!,
                        productData: productData,
                        imagePaths: imagePaths,
                      ),
                    );
                  },
                  isLoading: isLoading,
                );
              },
            ),
          AdminProductDetailErrorState() => getErrorWidgetFromMessage(
            state.message,
            onRetry: () => context.read<AdminProductDetailBloc>().add(
              LoadProductDetailEvent(id: widget.productId!),
            ),
            showBackButton: true,
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  Map<String, dynamic> _mapProductDetailToFormData(dynamic productDetail) {
    return {
      'name': productDetail.name,
      'slug': productDetail.slug,
      'description': productDetail.description ?? '',
      'price': productDetail.price,
      'discount_price': productDetail.discountPrice,
      'stock': productDetail.stock,
      'is_active': productDetail.isActive,
      'category_id': productDetail.category?.id,
      'images': productDetail.images
          .map(
            (image) => {'id': image.id, 'url': image.url, 'order': image.order},
          )
          .toList(),
    };
  }
}
