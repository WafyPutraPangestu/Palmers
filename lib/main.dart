import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:palmers/features/address/presentation/bloc/address_action_bloc.dart';
import 'package:palmers/features/address/presentation/bloc/address_detail_bloc.dart';
import 'package:palmers/features/address/presentation/bloc/address_list_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/category/category_upsert_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_options_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/order/admin_order_statistics_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_detail_bloc.dart';
import 'package:palmers/features/admin/presentation/bloc/product/admin_product_upsert_bloc.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_event.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_items_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/category_bloc.dart';
import 'package:palmers/features/category/presentation/bloc/featured_categories_bloc.dart';
import 'package:palmers/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:palmers/features/orders/presentation/bloc/order_bloc.dart';
import 'package:palmers/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:palmers/features/products/presentation/bloc/product_bloc.dart';
import 'package:palmers/features/products/presentation/bloc/featured_products_bloc.dart';
import 'package:palmers/features/presentation/bloc/theme_event.dart';
import 'package:palmers/features/presentation/bloc/theme_state.dart';
import 'package:palmers/features/rating/presentation/bloc/product_ratings_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_actions_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_detail_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/rating_eligibility_bloc.dart';
import 'package:palmers/features/rating/presentation/bloc/user_ratings_bloc.dart';
import 'core/config/app_config.dart';
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/theme/presentation/bloc/theme_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await setupDependencyInjection();
  await initializeDateFormatting('id_ID', null);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const PalmersApp());
}

class PalmersApp extends StatelessWidget {
  const PalmersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(
          create: (context) => getIt<ThemeBloc>()..add(LoadThemeEvent()),
        ),
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<CategoryBloc>(create: (context) => getIt<CategoryBloc>()),
        BlocProvider<CategoryUpsertBloc>(
          create: (context) => getIt<CategoryUpsertBloc>(),
        ),

        BlocProvider<AdminCategoryDetailBloc>(
          create: (context) => getIt<AdminCategoryDetailBloc>(),
        ),

        BlocProvider<FeaturedCategoriesBloc>(
          create: (context) => getIt<FeaturedCategoriesBloc>(),
        ),
        BlocProvider<ProductBloc>(create: (context) => getIt<ProductBloc>()),
        BlocProvider<FeaturedProductsBloc>(
          create: (context) => getIt<FeaturedProductsBloc>(),
        ),
        BlocProvider<CartItemsBloc>(
          create: (context) => getIt<CartItemsBloc>(),
        ),
        BlocProvider<CartSummaryBloc>(
          create: (context) => getIt<CartSummaryBloc>(),
        ),
        BlocProvider<AddressListBloc>(
          create: (context) => getIt<AddressListBloc>(),
        ),
        BlocProvider<AddressActionBloc>(
          create: (context) => getIt<AddressActionBloc>(),
        ),
        BlocProvider<AddressDetailBloc>(
          create: (context) => getIt<AddressDetailBloc>(),
        ),
        BlocProvider<CheckoutBloc>(create: (context) => getIt<CheckoutBloc>()),
        BlocProvider<PaymentBloc>(create: (context) => getIt<PaymentBloc>()),
        BlocProvider<OrderBloc>(create: (context) => getIt<OrderBloc>()),
        BlocProvider<AdminProductBloc>(
          create: (context) => getIt<AdminProductBloc>(),
        ),
        BlocProvider<AdminProductDetailBloc>(
          create: (context) => getIt<AdminProductDetailBloc>(),
        ),
        BlocProvider<AdminProductUpsertBloc>(
          create: (context) => getIt<AdminProductUpsertBloc>(),
        ),
        BlocProvider<AdminOrderBloc>(
          create: (context) => getIt<AdminOrderBloc>(),
        ),
        BlocProvider<AdminOrderDetailBloc>(
          create: (context) => getIt<AdminOrderDetailBloc>(),
        ),
        BlocProvider<AdminOrderOptionsBloc>(
          create: (context) => getIt<AdminOrderOptionsBloc>(),
        ),
        BlocProvider<AdminOrderStatisticsBloc>(
          create: (context) => getIt<AdminOrderStatisticsBloc>(),
        ),
        BlocProvider<UserRatingsBloc>(
          create: (context) => getIt<UserRatingsBloc>(),
        ),
        BlocProvider<ProductRatingsBloc>(
          create: (context) => getIt<ProductRatingsBloc>(),
        ),
        BlocProvider<RatingDetailBloc>(
          create: (context) => getIt<RatingDetailBloc>(),
        ),
        BlocProvider<RatingActionsBloc>(
          create: (context) => getIt<RatingActionsBloc>(),
        ),
        BlocProvider<RatingEligibilityBloc>(
          create: (context) => getIt<RatingEligibilityBloc>(),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState is ThemeLoadedState
                ? themeState.themeMode
                : ThemeMode.system,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
            navigatorKey: AppRouter.navigatorKey,
            initialRoute: AppRouter.initialRoute,
            onGenerateRoute: AppRouter.onGenerateRoute,
            onUnknownRoute: AppRouter.onUnknownRoute,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.0)),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
