import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_featured_products_use_case.dart';
import 'featured_products_event.dart';
import 'featured_products_state.dart';

class FeaturedProductsBloc
    extends Bloc<FeaturedProductsEvent, FeaturedProductsState> {
  final GetFeaturedProductsUseCase getFeaturedProductsUseCase;

  FeaturedProductsBloc({required this.getFeaturedProductsUseCase})
    : super(FeaturedProductsInitialState()) {
    on<LoadFeaturedProductsEvent>(_onLoadFeaturedProducts);
    on<RefreshFeaturedProductsEvent>(_onRefreshFeaturedProducts);
  }

  Future<void> _onLoadFeaturedProducts(
    LoadFeaturedProductsEvent event,
    Emitter<FeaturedProductsState> emit,
  ) async {
    if (event.refresh || state is FeaturedProductsInitialState) {
      emit(FeaturedProductsLoadingState());
    }

    final result = await getFeaturedProductsUseCase(
      GetFeaturedProductsParams(limit: event.limit),
    );

    result.fold(
      (failure) => emit(FeaturedProductsErrorState(failure.message)),
      (products) => emit(FeaturedProductsLoadedState(products: products)),
    );
  }

  Future<void> _onRefreshFeaturedProducts(
    RefreshFeaturedProductsEvent event,
    Emitter<FeaturedProductsState> emit,
  ) async {
    add(LoadFeaturedProductsEvent(refresh: true, limit: event.limit));
  }
}
