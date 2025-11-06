import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/screens/home_screen.dart';
import 'package:sportsmatch_plus/screens/my_events_screen.dart';
import 'package:sportsmatch_plus/screens/profile_screen.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

/// Bottom navigation bar for main app sections.
class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  /// Handles item taps: calls [onTap] if provided or navigates via GoRouter.
  void _handleNavigation(BuildContext context, int index) {
    if (onTap != null) {
      onTap!(index);
      return;
    }

    // Define las rutas según el índice
    String? targetRoute;
    switch (index) {
      case 0:
        targetRoute = RouteNames.home;
        break;
      case 1:
        targetRoute = RouteNames.myEvents;
        break;
      case 2:
        targetRoute = RouteNames.profile;
        break;
      default:
        return;
    }

    if (index != currentIndex) {
      context.goNamed(targetRoute);
    }
  }

  /// Builds a [BottomNavigationBar] with three fixed destinations.
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) => _handleNavigation(context, index),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textLight,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Inicio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today),
          label: 'Mis Eventos',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
    );
  }
}
