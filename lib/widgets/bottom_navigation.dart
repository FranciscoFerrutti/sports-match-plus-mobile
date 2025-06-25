import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/screens/home_screen.dart';
import 'package:sportsmatch_plus/screens/my_events_screen.dart';
import 'package:sportsmatch_plus/screens/profile_screen.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  void _handleNavigation(BuildContext context, int index) {
    // Si hay un onTap personalizado (como en PageView), úsalo
    if (onTap != null) {
      onTap!(index);
      return;
    }

    // Navegación por defecto para pantallas individuales
    Widget targetScreen;
    switch (index) {
      case 0:
        targetScreen = const HomeScreen();
        break;
      case 1:
        targetScreen = const MyEventsScreen();
        break;
      case 2:
        targetScreen = const ProfileScreen();
        break;
      default:
        return;
    }

    if (index != currentIndex) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => targetScreen),
      );
    }
  }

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