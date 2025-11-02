import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/mixins/error_handler_mixin.dart';
import 'package:palmers/core/router/app_router.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_detail_event.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_detail_state.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_upsert_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_upsert_event.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_upsert_state.dart';
import 'package:palmers/features/admin/presentation/widgets/category/category_form.dart';
import 'package:palmers/features/admin/presentation/widgets/category/category_form_loading.dart';
import 'package:palmers/features/category/presentation/bloc/category_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/category_event.dart';
import '../../../../core/extensions/context_extension.dart';

class AdminCategoryUpsertPage extends StatefulWidget {
  final int? categoryId;

  const AdminCategoryUpsertPage({super.key, this.categoryId});

  @override
  State<AdminCategoryUpsertPage> createState() =>
      _AdminCategoryUpsertPageState();
}

class _AdminCategoryUpsertPageState extends State<AdminCategoryUpsertPage>
    with ErrorHandlerMixin {
  bool get isEditing => widget.categoryId != null;

  Map<String, List<String>>? _validationErrors;
  String? _generalErrorMessage;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      context.read<AdminCategoryDetailBloc>().add(
        LoadCategoryDetailEvent(id: widget.categoryId!),
      );
    }
  }

  void _handleValidationError(CategoryUpsertValidationErrorState state) {
    setState(() {
      _validationErrors = state.errors;
      _generalErrorMessage = null;
    });
  }

  void _handleGeneralError(String message) {
    setState(() {
      _generalErrorMessage = message;
      _validationErrors = null;
    });
  }

  void _clearErrors() {
    if (_validationErrors != null || _generalErrorMessage != null) {
      setState(() {
        _validationErrors = null;
        _generalErrorMessage = null;
      });

      context.read<CategoryUpsertBloc>().add(
        const ClearCategoryUpsertErrorEvent(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Kategori' : 'Tambah Kategori'),
        backgroundColor: context.colorScheme.primary,
        foregroundColor: context.colorScheme.onPrimary,
        elevation: 0,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<CategoryUpsertBloc, CategoryUpsertState>(
            listener: (context, state) {
              if (state is CategoryUpsertSuccessState) {
                context.showSuccessSnackBar(state.message);

                context.read<CategoryBloc>().add(
                  const LoadCategoriesEvent(refresh: true),
                );
                NavigationHelper.pop();
              } else if (state is CategoryUpsertValidationErrorState) {
                _handleValidationError(state);
              } else if (state is CategoryUpsertErrorState) {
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
      return BlocBuilder<CategoryUpsertBloc, CategoryUpsertState>(
        builder: (context, upsertState) {
          final bool isLoading =
              upsertState is CategoryUpsertLoadingState &&
              (upsertState.type == CategoryUpsertStateType.create);

          return CategoryForm(
            onSubmit: (categoryData, imagePath) {
              context.read<CategoryUpsertBloc>().add(
                CreateCategoryEvent(
                  categoryData: categoryData,
                  imagePath: imagePath,
                ),
              );
            },
            isLoading: isLoading,
            validationErrors: _validationErrors,
            generalErrorMessage: _generalErrorMessage,
            onClearError: _clearErrors,
          );
        },
      );
    }

    return BlocBuilder<AdminCategoryDetailBloc, CategoryDetailState>(
      builder: (context, state) {
        return switch (state) {
          CategoryDetailInitialState() => const CategoryFormLoading(),
          CategoryDetailLoadingState() => const CategoryFormLoading(),
          CategoryDetailLoadedState() =>
            BlocBuilder<CategoryUpsertBloc, CategoryUpsertState>(
              builder: (context, upsertState) {
                final bool isLoading =
                    upsertState is CategoryUpsertLoadingState &&
                    (upsertState.type == CategoryUpsertStateType.update);

                return CategoryForm(
                  initialData: _mapCategoryDetailToFormData(
                    state.categoryDetail,
                  ),
                  onSubmit: (categoryData, imagePath) {
                    context.read<CategoryUpsertBloc>().add(
                      UpdateCategoryEvent(
                        id: widget.categoryId!,
                        categoryData: categoryData,
                        imagePath: imagePath,
                      ),
                    );
                  },
                  onDeleteImage: () {
                    context.read<CategoryUpsertBloc>().add(
                      UpdateCategoryEvent(
                        id: widget.categoryId!,
                        categoryData: {
                          'name': state.categoryDetail.name,
                          'slug': state.categoryDetail.slug,
                        },
                        deleteImage: true,
                      ),
                    );
                  },
                  isLoading: isLoading,
                  validationErrors: _validationErrors,
                  generalErrorMessage: _generalErrorMessage,
                  onClearError: _clearErrors,
                );
              },
            ),
          CategoryDetailErrorState() => getErrorWidgetFromMessage(
            state.message,
            onRetry: () => context.read<AdminCategoryDetailBloc>().add(
              LoadCategoryDetailEvent(id: widget.categoryId!),
            ),
            showBackButton: true,
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  Map<String, dynamic> _mapCategoryDetailToFormData(dynamic categoryDetail) {
    return {
      'name': categoryDetail.name,
      'slug': categoryDetail.slug,
      'image_url': categoryDetail.imageUrl,
    };
  }
}
