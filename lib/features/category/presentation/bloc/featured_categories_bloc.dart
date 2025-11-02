import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_featured_categories_use_case.dart';
import 'featured_categories_event.dart';
import 'featured_categories_state.dart';

class FeaturedCategoriesBloc
    extends Bloc<FeaturedCategoriesEvent, FeaturedCategoriesState> {
  final GetFeaturedCategoriesUseCase getFeaturedCategoriesUseCase;

  FeaturedCategoriesBloc({required this.getFeaturedCategoriesUseCase})
    : super(FeaturedCategoriesInitialState()) {
    on<LoadFeaturedCategoriesEvent>(_onLoadFeaturedCategories);
    on<RefreshFeaturedCategoriesEvent>(_onRefreshFeaturedCategories);
  }

  Future<void> _onLoadFeaturedCategories(
    LoadFeaturedCategoriesEvent event,
    Emitter<FeaturedCategoriesState> emit,
  ) async {
    if (state is FeaturedCategoriesLoadedState && !event.forceRefresh) {
      return;
    }

    emit(FeaturedCategoriesLoadingState());

    final result = await getFeaturedCategoriesUseCase(
      GetFeaturedCategoriesParams(limit: event.limit),
    );

    result.fold(
      (failure) => emit(FeaturedCategoriesErrorState(failure.message)),
      (categories) => emit(FeaturedCategoriesLoadedState(categories)),
    );
  }

  Future<void> _onRefreshFeaturedCategories(
    RefreshFeaturedCategoriesEvent event,
    Emitter<FeaturedCategoriesState> emit,
  ) async {
    add(LoadFeaturedCategoriesEvent(limit: event.limit, forceRefresh: true));
  }
}
