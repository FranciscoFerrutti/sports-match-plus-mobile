import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/empty_state.dart';
import 'package:sportsmatch_plus/screens/edit_profile_screen.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

// Pantalla completa (para navegación directa)
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfileScreenContent();
  }
}

// Contenido para usar en PageView
class ProfileScreenContent extends StatefulWidget {
  const ProfileScreenContent({super.key});

  @override
  State<ProfileScreenContent> createState() => _ProfileScreenContentState();
}

class _ProfileScreenContentState extends State<ProfileScreenContent> {

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppColors.primary),
              title: const Text('Editar perfil'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const EditProfileScreen(),
                  ),
                ).then((_) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() {});
                  });

                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.of(context).pop();
                _showLogoutDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro que querés cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AuthProvider>().logout();
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/login',
                    (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _init();
    });
  }

  Future<void> _init() async {
    final authProvider = context.read<AuthProvider>();

    if (authProvider.userId == 0) {
      if (mounted) context.goNamed(RouteNames.login);
      return;
    }

    final userProvider = context.read<UserProvider>();
    await userProvider.loadUser(authProvider.userId.toString());

    if (userProvider.user == null && mounted) {
      context.goNamed(RouteNames.login);
    }
  }



  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final sports = context.watch<SportProvider>().sports;
    final sportMap = {for (var sport in sports) sport.id: sport.name};

    if (user == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Perfil',
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.textOnPrimary),
            onPressed: () => _showProfileMenu(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey[400],
                    child: user.profileImageUrl != null
                        ? ClipOval(
                      child: Image.network(
                        user.profileImageUrl!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Text(
                            user.initials,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          );
                        },
                      ),
                    )
                        : Text(
                      user.initials,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${user.firstName} ${user.lastName}',
                          style: const TextStyle(
                            color: AppColors.textOnPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: AppColors.secondary, size: 20),
                            const SizedBox(width: 4),
                            Text(
                              user.ratingValue.toString(),
                              style: const TextStyle(color: AppColors.textOnPrimary, fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.matchesPlayed} partidos',
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user.experienceLevel,
                            style: const TextStyle(
                              color: AppColors.secondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Mis Datos Section
            const Text(
              'Mis Datos',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Divider(thickness: 2, color: AppColors.divider),
            const SizedBox(height: 16),

            _buildDataRow(Icons.location_on, user.country),
            const SizedBox(height: 12),
            _buildDataRow(Icons.phone, user.phoneNumber),
            const SizedBox(height: 12),
            _buildDataRow(Icons.calendar_today, user.birthDate),
            const SizedBox(height: 12),
            _buildDataRow(Icons.email, user.email),

            const SizedBox(height: 32),

            // Mis Deportes Section
            const Text(
              'Mis Deportes',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Divider(thickness: 2, color: AppColors.divider),
            const SizedBox(height: 16),

            user.sports.isEmpty
                ? const EmptyState(
              message: 'No elegiste ningún deporte',
            )
                : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: user.sports
                  .where((sport) => sportMap.containsKey(sport))
                  .map((sport) {
                return Chip(
                  label: Text(sportMap[sport]!),
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  labelStyle: const TextStyle(color: AppColors.primary),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            // Mis Ubicaciones Section
            const Text(
              'Mis Ubicaciones',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Divider(thickness: 2, color: AppColors.divider),
            const SizedBox(height: 16),

            user.locations.isEmpty
                ? const EmptyState(
              message: 'No elegiste ninguna ubicación',
            )
                : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: user.locations.map((location) {
                return Chip(
                  label: Text(location),
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  labelStyle: const TextStyle(color: AppColors.primary),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 24,
        ),
        const SizedBox(width: 16),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}