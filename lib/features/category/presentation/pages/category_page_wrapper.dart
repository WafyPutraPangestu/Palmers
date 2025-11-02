import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/category_state.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import 'category_list_page.dart';

class CategoryPageWrapper extends StatefulWidget {
  const CategoryPageWrapper({super.key});

  @override
  State<CategoryPageWrapper> createState() => _CategoryPageWrapperState();
}

class _CategoryPageWrapperState extends State<CategoryPageWrapper> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<CategoryBloc>();
      final state = bloc.state;

      if (state is CategoryInitialState ||
          (state is CategoryLoadedState && state.categories.isEmpty)) {
        bloc.add(const LoadCategoriesEvent(refresh: true));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const CategoryListPage();
  }
}
