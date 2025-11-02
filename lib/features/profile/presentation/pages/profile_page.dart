import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palmers/core/enums/user_role.dart';
import 'package:palmers/core/extensions/context_extension.dart';
import 'package:palmers/core/extensions/navigation_extension.dart';
import 'package:palmers/core/utils/app_logger.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_event.dart';
import 'package:palmers/features/auth/presentation/bloc/auth_state.dart';
import 'package:palmers/features/theme/presentation/bloc/theme_bloc.dart';
import 'package:palmers/features/presentation/bloc/theme_event.dart';
import 'package:palmers/features/presentation/bloc/theme_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profil'),
        actions: [
          // Theme toggle button di AppBar
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              final isDarkMode =
                  themeState is ThemeLoadedState &&
                  themeState.themeMode == ThemeMode.dark;

              return IconButton(
                icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
                onPressed: () {
                  final newThemeMode = isDarkMode
                      ? ThemeMode.light
                      : ThemeMode.dark;

                  context.read<ThemeBloc>().add(ChangeThemeEvent(newThemeMode));
                },
                tooltip: isDarkMode ? 'Mode Terang' : 'Mode Gelap',
              );
            },
          ),
        ],
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is UnauthenticatedState) {
            context.showSuccessSnackBar('Logout berhasil');
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.goToLogin();
            });
          } else if (state is AuthErrorState &&
              state.type == AuthStateType.logout) {
            context.showErrorSnackBar(state.message);
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthenticatedState) {
              return _buildAuthenticatedProfile(context, state);
            } else if (state is AuthLoadingState) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return _buildUnauthenticatedProfile(context);
            }
          },
        ),
      ),
    );
  }

  Widget _buildAuthenticatedProfile(
    BuildContext context,
    AuthenticatedState state,
  ) {
    final user = state.user;
    return RefreshIndicator(
      onRefresh: () async {
        context.read<AuthBloc>().add(GetCurrentUserEvent());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // User Profile Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: context.colorScheme.primaryContainer,
                      backgroundImage: user.profile?.avatarUrl != null
                          ? NetworkImage(user.profile!.avatarUrl!)
                          : null,
                      child: user.profile?.avatarUrl == null
                          ? Text(
                              user.name.isNotEmpty
                                  ? user.name[0].toUpperCase()
                                  : 'U',
                              style: context.textTheme.headlineMedium?.copyWith(
                                color: context.colorScheme.onPrimaryContainer,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: context.textTheme.bodyLarge?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Theme Settings Section
            _buildSettingsSection(context),

            const SizedBox(height: 16),

            if (user.role == UserRole.user) ...[
              // Main Menu Items
              _buildMenuItem(
                context,
                icon: Icons.shopping_bag_outlined,
                title: 'Pesanan Saya',
                subtitle: 'Lihat riwayat pesanan',
                onTap: () => context.goToOrders(),
              ),
              _buildMenuItem(
                context,
                icon: Icons.star_outline,
                title: 'Rating & Ulasan',
                subtitle: 'Lihat dan kelola ulasan Anda',
                onTap: () => context.goToRatings(),
              ),
              _buildMenuItem(
                context,
                icon: Icons.location_on_outlined,
                title: 'Alamat Pengiriman',
                subtitle: 'Kelola alamat pengiriman Anda',
                onTap: () => context.goToAddresses(),
              ),
            ],

            const SizedBox(height: 24),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  final isLoading =
                      state is AuthLoadingState &&
                      state.type == AuthStateType.logout;
                  return OutlinedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () => _showLogoutDialog(context),
                    icon: isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.logout, color: Colors.red),
                    label: Text(
                      isLoading ? 'Logging out...' : 'Logout',
                      style: const TextStyle(color: Colors.red),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.settings_outlined,
                  color: context.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Pengaturan',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Theme Mode Selector
            BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, themeState) {
                ThemeMode currentMode = ThemeMode.system;
                if (themeState is ThemeLoadedState) {
                  currentMode = themeState.themeMode;
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tema Aplikasi',
                      style: context.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Theme options
                    _buildThemeOption(
                      context,
                      icon: Icons.brightness_auto,
                      title: 'Ikuti Sistem',
                      subtitle: 'Sesuaikan dengan pengaturan perangkat',
                      isSelected: currentMode == ThemeMode.system,
                      onTap: () {
                        context.read<ThemeBloc>().add(
                          ChangeThemeEvent(ThemeMode.system),
                        );
                      },
                    ),

                    _buildThemeOption(
                      context,
                      icon: Icons.light_mode,
                      title: 'Mode Terang',
                      subtitle: 'Tampilan dengan latar belakang terang',
                      isSelected: currentMode == ThemeMode.light,
                      onTap: () {
                        context.read<ThemeBloc>().add(
                          ChangeThemeEvent(ThemeMode.light),
                        );
                      },
                    ),

                    _buildThemeOption(
                      context,
                      icon: Icons.dark_mode,
                      title: 'Mode Gelap',
                      subtitle: 'Tampilan dengan latar belakang gelap',
                      isSelected: currentMode == ThemeMode.dark,
                      onTap: () {
                        context.read<ThemeBloc>().add(
                          ChangeThemeEvent(ThemeMode.dark),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? context.colorScheme.primaryContainer.withOpacity(0.3)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? context.colorScheme.primary
                  : context.colorScheme.onSurfaceVariant,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? context.colorScheme.primary
                          : context.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: context.colorScheme.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnauthenticatedProfile(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 80,
              color: context.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text('Anda belum login', style: context.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Silakan login untuk mengakses profil dan fitur lengkap',
              style: context.textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.goToLogin(),
              child: const Text('Login'),
            ),
            const SizedBox(height: 32),

            // Theme settings for unauthenticated users
            _buildSettingsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: context.colorScheme.primary),
        title: Text(
          title,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah Anda yakin ingin logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<AuthBloc>().add(LogoutEvent());
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showAppInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tentang Palmers'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aplikasi E-commerce Palmers'),
            SizedBox(height: 8),
            Text('Versi: 1.0.0'),
            SizedBox(height: 8),
            Text('© 2024 Palmers Team'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
