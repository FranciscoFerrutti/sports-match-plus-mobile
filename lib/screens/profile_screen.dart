import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/bottom_navigation.dart';
import 'package:sportsmatch_plus/widgets/empty_state.dart';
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
class ProfileScreenContent extends StatelessWidget {
  const ProfileScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Perfil',
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: AppColors.textOnPrimary),
            onPressed: () {},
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
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fran Ferr',
                          style: TextStyle(
                            color: AppColors.textOnPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: AppColors.secondary, size: 20),
                            const SizedBox(width: 4),
                            const Text(
                              '0.0',
                              style: TextStyle(color: AppColors.textOnPrimary, fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '0 partidos',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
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

            _buildDataRow(Icons.location_on, 'Argentina'),
            const SizedBox(height: 12),
            _buildDataRow(Icons.phone, '+54 11 40931411'),
            const SizedBox(height: 12),
            _buildDataRow(Icons.calendar_today, '22/07/2002'),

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

            const EmptyState(
              message: 'No elegiste ningún deporte',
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

            const EmptyState(
              message: 'No elegiste ninguna ubicación',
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