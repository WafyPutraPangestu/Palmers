import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/products/presentation/bloc/featured_products_state.dart';
import '../bloc/featured_products_bloc.dart';
import '../bloc/featured_products_event.dart';
import 'featured_products_section.dart';

class FeaturedProductsSectionWrapper extends StatefulWidget {
  const FeaturedProductsSectionWrapper({super.key});

  @override
  State<FeaturedProductsSectionWrapper> createState() =>
      _FeaturedProductsSectionWrapperState();
}

class _FeaturedProductsSectionWrapperState
    extends State<FeaturedProductsSectionWrapper> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<FeaturedProductsBloc>();
      final state = bloc.state;

      if (state is FeaturedProductsInitialState) {
        bloc.add(const LoadFeaturedProductsEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const FeaturedProductsSection();
  }
}
