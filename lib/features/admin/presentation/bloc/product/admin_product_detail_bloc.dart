import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/admin/domain/usecases/product/get_admin_product_by_id_use_case.dart';
import 'admin_product_detail_event.dart';
import 'admin_product_detail_state.dart';

class AdminProductDetailBloc
    extends Bloc<AdminProductDetailEvent, AdminProductDetailState> {
  final GetAdminProductByIdUseCase getAdminProductByIdUseCase;

  AdminProductDetailBloc({required this.getAdminProductByIdUseCase})
    : super(AdminProductDetailInitialState()) {
    on<LoadProductDetailEvent>(_onLoadProductDetail);
  }

  Future<void> _onLoadProductDetail(
    LoadProductDetailEvent event,
    Emitter<AdminProductDetailState> emit,
  ) async {
    emit(AdminProductDetailLoadingState());

    final result = await getAdminProductByIdUseCase(
      GetAdminProductByIdParams(id: event.id),
    );

    result.fold(
      (failure) => emit(AdminProductDetailErrorState(failure.message)),
      (productDetail) =>
          emit(AdminProductDetailLoadedState(productDetail: productDetail)),
    );
  }
}
