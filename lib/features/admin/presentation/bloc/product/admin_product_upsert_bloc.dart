import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/errors/failure.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/admin/domain/usecases/product/create_product_use_case.dart';
import 'package:palmers/features/admin/domain/usecases/product/update_product_use_case.dart';
import 'admin_product_upsert_event.dart';
import 'admin_product_upsert_state.dart';

class AdminProductUpsertBloc
    extends Bloc<AdminProductUpsertEvent, AdminProductUpsertState> {
  final CreateProductUseCase createProductUseCase;
  final UpdateProductUseCase updateProductUseCase;

  AdminProductUpsertBloc({
    required this.createProductUseCase,
    required this.updateProductUseCase,
  }) : super(AdminProductUpsertInitialState()) {
    on<CreateProductEvent>(_onCreateProduct);
    on<UpdateProductEvent>(_onUpdateProduct);
    on<ClearProductUpsertErrorEvent>(_onClearError);
  }

  Future<void> _onCreateProduct(
    CreateProductEvent event,
    Emitter<AdminProductUpsertState> emit,
  ) async {
    emit(
      const AdminProductUpsertLoadingState(
        type: AdminProductUpsertStateType.create,
      ),
    );

    final result = await createProductUseCase(
      CreateProductParams(
        productData: event.productData,
        imagePaths: event.imagePaths,
      ),
    );

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          AppLogger.info(
            "Create product validation errors occurred: ${failure.errors}",
          );
          emit(
            AdminProductUpsertValidationErrorState(
              failure.message,
              errors: failure.errors,
              type: AdminProductUpsertStateType.create,
            ),
          );
        } else {
          AppLogger.error('Create product error: ${failure.message}');
          emit(
            AdminProductUpsertErrorState(
              failure.message,
              errorType: AdminProductUpsertStateType.create,
            ),
          );
        }
      },
      (createdProduct) {
        emit(
          AdminProductUpsertSuccessState(
            message: 'Produk berhasil ditambahkan',
            actionType: AdminProductUpsertActionType.create,
            product: createdProduct,
          ),
        );
      },
    );
  }

  Future<void> _onUpdateProduct(
    UpdateProductEvent event,
    Emitter<AdminProductUpsertState> emit,
  ) async {
    emit(
      const AdminProductUpsertLoadingState(
        type: AdminProductUpsertStateType.update,
      ),
    );

    final result = await updateProductUseCase(
      UpdateProductParams(
        id: event.id,
        productData: event.productData,
        imagePaths: event.imagePaths,
        deleteImageIds: event.deleteImageIds,
      ),
    );

    result.fold(
      (failure) {
        if (failure is ValidationFailure) {
          AppLogger.info(
            "Update product validation errors occurred: ${failure.errors}",
          );
          emit(
            AdminProductUpsertValidationErrorState(
              failure.message,
              errors: failure.errors,
              type: AdminProductUpsertStateType.update,
            ),
          );
        } else {
          AppLogger.error('Update product error: ${failure.message}');
          emit(
            AdminProductUpsertErrorState(
              failure.message,
              errorType: AdminProductUpsertStateType.update,
            ),
          );
        }
      },
      (updatedProduct) {
        emit(
          AdminProductUpsertSuccessState(
            message: 'Produk berhasil diperbarui',
            actionType: AdminProductUpsertActionType.update,
            product: updatedProduct,
          ),
        );
      },
    );
  }

  Future<void> _onClearError(
    ClearProductUpsertErrorEvent event,
    Emitter<AdminProductUpsertState> emit,
  ) async {
    if (state is AdminProductUpsertErrorState ||
        state is AdminProductUpsertValidationErrorState) {
      emit(AdminProductUpsertInitialState());
    }
  }
}
