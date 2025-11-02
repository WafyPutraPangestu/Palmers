import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/featured_categories_state.dart';
import '../bloc/featured_categories_bloc.dart';
import '../bloc/featured_categories_event.dart';
import 'featured_categories_section.dart';

class FeaturedCategoriesSectionWrapper extends StatefulWidget {
  const FeaturedCategoriesSectionWrapper({super.key});

  @override
  State<FeaturedCategoriesSectionWrapper> createState() =>
      _FeaturedCategoriesSectionWrapperState();
}

class _FeaturedCategoriesSectionWrapperState
    extends State<FeaturedCategoriesSectionWrapper> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<FeaturedCategoriesBloc>();
      final state = bloc.state;

      if (state is FeaturedCategoriesInitialState) {
        bloc.add(const LoadFeaturedCategoriesEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const FeaturedCategoriesSection();
  }
}
