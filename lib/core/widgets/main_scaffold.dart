import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/enums/user_role.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/router/navigation_helper.dart';
import 'package:palmers/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_state.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_bloc.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_event.dart';
import 'package:palmers/features/cart/presentation/bloc/cart_summary_state.dart';
import 'package:palmers/features/home/presentation/pages/home_page.dart';
import 'package:palmers/features/cart/presentation/pages/cart_page.dart';
import 'package:palmers/features/orders/presentation/pages/order_list_page.dart';
import 'package:palmers/features/profile/presentation/pages/profile_page.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});
  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartSummaryBloc>().add(LoadCartSummaryEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is AuthenticatedState) {
          final user = authState.user;
          if (user.role == UserRole.admin) {
            return _buildAdminScaffold();
          } else {
            return _buildUserScaffold();
          }
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          NavigationHelper.goToLogin();
        });
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }

  Widget _buildUserScaffold() {
    final List<Widget> userPages = [
      const HomePage(),
      const CartPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: userPages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: context.colorScheme.primary,
        unselectedItemColor: context.colorScheme.onSurface.withOpacity(0.6),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: BlocBuilder<CartSummaryBloc, CartSummaryState>(
              builder: (context, cartState) {
                int cartItemCount = 0;
                if (cartState is CartSummaryLoadedState) {
                  cartItemCount = cartState.summary.totalItems;
                }
                return _buildCartIcon(cartItemCount, _currentIndex == 1);
              },
            ),
            label: 'Keranjang',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildAdminScaffold() {
    final List<Widget> adminPages = [
      const AdminDashboardPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: adminPages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: context.colorScheme.secondary,
        unselectedItemColor: context.colorScheme.onSurface.withOpacity(0.6),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  Widget _buildCartIcon(int itemCount, bool isActive) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(isActive ? Icons.shopping_cart : Icons.shopping_cart_outlined),
        if (itemCount > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                itemCount > 99 ? '99+' : '$itemCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}

class OldMainScaffold extends StatefulWidget {
  const OldMainScaffold({super.key});
  @override
  State<OldMainScaffold> createState() => _OldMainScaffoldState();
}

class _OldMainScaffoldState extends State<OldMainScaffold> {
  int _currentIndex = 0;
  late PageController _pageController;
  final List<Widget> _pages = const [
    HomePage(),
    CartPage(),
    OrderListPage(),
    ProfilePage(),
  ];
  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartSummaryBloc>().add(const LoadCartSummaryEvent());
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onBottomNavTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    if (index == 1) {
      context.read<CartSummaryBloc>().add(const RefreshCartSummaryEvent());
    }
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    if (index == 1) {
      context.read<CartSummaryBloc>().add(const RefreshCartSummaryEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: _pages,
      ),
      bottomNavigationBar: BlocBuilder<CartSummaryBloc, CartSummaryState>(
        builder: (context, cartState) {
          int cartItemCount = 0;
          if (cartState is CartSummaryLoadedState) {
            cartItemCount = cartState.summary.totalItems;
          }
          return BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _currentIndex,
            onTap: _onBottomNavTapped,
            selectedItemColor: Theme.of(context).colorScheme.primary,
            unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              BottomNavigationBarItem(
                icon: _buildCartIcon(cartItemCount, false),
                activeIcon: _buildCartIcon(cartItemCount, true),
                label: 'Keranjang',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long),
                label: 'Pesanan',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartIcon(int itemCount, bool isActive) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(isActive ? Icons.shopping_cart : Icons.shopping_cart_outlined),
        if (itemCount > 0)
          Positioned(
            right: -6,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                itemCount > 99 ? '99+' : '$itemCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
