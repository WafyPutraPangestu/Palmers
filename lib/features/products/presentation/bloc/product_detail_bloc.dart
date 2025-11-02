import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_product_by_slug_use_case.dart';
import '../../domain/usecases/get_related_products_use_case.dart';
import 'product_detail_event.dart';
import 'product_detail_state.dart';

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetProductBySlugUseCase getProductBySlugUseCase;
  final GetRelatedProductsUseCase getRelatedProductsUseCase;

  ProductDetailBloc({
    required this.getProductBySlugUseCase,
    required this.getRelatedProductsUseCase,
  }) : super(ProductDetailInitialState()) {
    on<LoadProductDetailEvent>(_onLoadProductDetail);
    on<LoadRelatedProductsEvent>(_onLoadRelatedProducts);
    on<RefreshProductDetailEvent>(_onRefreshProductDetail);
  }

  Future<void> _onLoadProductDetail(
    LoadProductDetailEvent event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (event.refresh || state is ProductDetailInitialState) {
      emit(ProductDetailLoadingState(slug: event.slug));
    }

    final result = await getProductBySlugUseCase(
      GetProductBySlugParams(slug: event.slug),
    );

    result.fold((failure) => emit(ProductDetailErrorState(failure.message)), (
      product,
    ) {
      final loadedState = ProductDetailLoadedState(
        product: product,
        relatedProducts: const [],
      );
      emit(loadedState);

      // Load related products after main product is loaded
      add(LoadRelatedProductsEvent(productId: product.id));
    });
  }

  Future<void> _onLoadRelatedProducts(
    LoadRelatedProductsEvent event,
    Emitter<ProductDetailState> emit,
  ) async {
    if (state is ProductDetailLoadedState) {
      final currentState = state as ProductDetailLoadedState;
      emit(currentState.copyWith(isLoadingRelated: true));

      final result = await getRelatedProductsUseCase(
        GetRelatedProductsParams(
          productId: event.productId,
          limit: event.limit,
        ),
      );

      result.fold(
        (failure) {
          // Keep current state but stop loading indicator
          emit(currentState.copyWith(isLoadingRelated: false));
        },
        (relatedProducts) {
          emit(
            currentState.copyWith(
              relatedProducts: relatedProducts,
              isLoadingRelated: false,
            ),
          );
        },
      );
    }
  }

  Future<void> _onRefreshProductDetail(
    RefreshProductDetailEvent event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(ProductDetailInitialState());
    add(LoadProductDetailEvent(slug: event.slug, refresh: true));
  }
}
