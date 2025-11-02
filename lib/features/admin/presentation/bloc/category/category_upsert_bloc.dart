import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/features/admin/domain/usecases/category/create_category_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/category/update_category_use_case.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_upsert_event.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_upsert_state.dart';

class CategoryUpsertBloc
    extends Bloc<CategoryUpsertEvent, CategoryUpsertState> {
  final CreateCategoryUseCase createCategoryUseCase;
  final UpdateCategoryUseCase updateCategoryUseCase;

  CategoryUpsertBloc({
    required this.createCategoryUseCase,
    required this.updateCategoryUseCase,
  }) : super(CategoryUpsertInitialState()) {
    on<CreateCategoryEvent>(_onCreateCategory);
    on<UpdateCategoryEvent>(_onUpdateCategory);
    on<ClearCategoryUpsertErrorEvent>(_onClearError);
  }

  Future<void> _onCreateCategory(
    CreateCategoryEvent event,
    Emitter<CategoryUpsertState> emit,
  ) async {
    emit(
      const CategoryUpsertLoadingState(type: CategoryUpsertStateType.create),
    );

    final result = await createCategoryUseCase(
      CreateCategoryParams(
        categoryData: event.categoryData,
        image: event.imagePath,
      ),
    );

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            CategoryUpsertValidationErrorState(
              failure.message,
              errors: failure.errors,
              type: CategoryUpsertStateType.create,
            ),
          );
        } else {
          emit(
            CategoryUpsertErrorState(
              failure.message,
              errorType: CategoryUpsertStateType.create,
            ),
          );
        }
      },
      (createdCategory) {
        emit(
          CategoryUpsertSuccessState(
            message: 'Kategori berhasil ditambahkan',
            actionType: CategoryUpsertActionType.create,
            category: createdCategory,
          ),
        );
      },
    );
  }

  Future<void> _onUpdateCategory(
    UpdateCategoryEvent event,
    Emitter<CategoryUpsertState> emit,
  ) async {
    emit(
      const CategoryUpsertLoadingState(type: CategoryUpsertStateType.update),
    );

    final result = await updateCategoryUseCase(
      UpdateCategoryParams(
        id: event.id,
        categoryData: event.categoryData,
        image: event.imagePath,
        deleteImage: event.deleteImage,
      ),
    );

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          emit(
            CategoryUpsertValidationErrorState(
              failure.message,
              errors: failure.errors,
              type: CategoryUpsertStateType.update,
            ),
          );
        } else {
          emit(
            CategoryUpsertErrorState(
              failure.message,
              errorType: CategoryUpsertStateType.update,
            ),
          );
        }
      },
      (updatedCategory) {
        emit(
          CategoryUpsertSuccessState(
            message: 'Kategori berhasil diperbarui',
            actionType: CategoryUpsertActionType.update,
            category: updatedCategory,
          ),
        );
      },
    );
  }

  Future<void> _onClearError(
    ClearCategoryUpsertErrorEvent event,
    Emitter<CategoryUpsertState> emit,
  ) async {
    emit(CategoryUpsertInitialState());
  }
}
