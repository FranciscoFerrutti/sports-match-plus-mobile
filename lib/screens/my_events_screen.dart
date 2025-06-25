import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/bottom_navigation.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

// Pantalla completa (para navegación directa)
class MyEventsScreen extends StatelessWidget {
  const MyEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MyEventsScreenContent();
  }
}

// Contenido para usar en PageView (sin bottom navigation)
class MyEventsScreenContent extends StatefulWidget {
  const MyEventsScreenContent({super.key});

  @override
  State<MyEventsScreenContent> createState() => _MyEventsScreenContentState();
}

class _MyEventsScreenContentState extends State<MyEventsScreenContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Mis Eventos',
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.secondary,
              indicatorWeight: 3,
              labelColor: AppColors.textOnPrimary,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'CREADOS'),
                Tab(text: 'ANOTADO'),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
                : TabBarView(
              controller: _tabController,
              children: [
                _buildEmptyEventsList('No tienes eventos creados'),
                _buildEmptyEventsList('No estás anotado en ningún evento'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyEventsList(String message) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.emptyStateBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}