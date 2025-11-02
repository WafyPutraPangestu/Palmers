import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/admin/domain/usecases/category/get_category_by_id_use_case.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_detail_event.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_detail_state.dart';

class AdminCategoryDetailBloc
    extends Bloc<CategoryDetailEvent, CategoryDetailState> {
  final GetCategoryByIdUseCase getCategoryByIdUseCase;

  AdminCategoryDetailBloc({required this.getCategoryByIdUseCase})
    : super(CategoryDetailInitialState()) {
    on<LoadCategoryDetailEvent>(_onLoadCategoryDetail);
    on<RefreshCategoryDetailEvent>(_onRefreshCategoryDetail);
  }

  Future<void> _onLoadCategoryDetail(
    LoadCategoryDetailEvent event,
    Emitter<CategoryDetailState> emit,
  ) async {
    emit(CategoryDetailLoadingState(id: event.id));

    final result = await getCategoryByIdUseCase(
      GetCategoryByIdParams(id: event.id),
    );

    result.fold((failure) => emit(CategoryDetailErrorState(failure.message)), (
      categoryDetail,
    ) {
      emit(CategoryDetailLoadedState(categoryDetail: categoryDetail));
    });
  }

  Future<void> _onRefreshCategoryDetail(
    RefreshCategoryDetailEvent event,
    Emitter<CategoryDetailState> emit,
  ) async {
    add(LoadCategoryDetailEvent(id: event.id));
  }
}
