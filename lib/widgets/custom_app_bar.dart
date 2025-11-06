import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

/// Application app bar with optional back button and custom actions.
///
/// Implements [PreferredSizeWidget] to be used directly in `Scaffold.appBar`.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBackButton = false,
  });

  /// Builds a themed [AppBar] with title, optional back button and actions.
  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textOnPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: AppColors.primary,
      elevation: 0,
      automaticallyImplyLeading: showBackButton,
      leading: showBackButton
          ? IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textOnPrimary),
        onPressed: () => context.pop(),
      )
          : null,
      actions: actions,
    );
  }

  /// Preferred size required by [PreferredSizeWidget].
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
