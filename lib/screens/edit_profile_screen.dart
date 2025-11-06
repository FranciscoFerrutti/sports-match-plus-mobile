import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/location_selector.dart';
import 'package:sportsmatch_plus/widgets/phone_input.dart';
import 'package:sportsmatch_plus/widgets/profile_picture.dart';
import 'package:sportsmatch_plus/widgets/save_button.dart';
import 'package:sportsmatch_plus/widgets/sports_selector.dart';

/// Screen to edit profile details, sports, locations and profile image.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = true;
  bool _imageUpdated = false;

  File? _newProfileImage;
  Uint8List? _currentImageBytes; // 🔹 bytes actuales (base64 decodificados)

  late final TextEditingController _phoneController;
  late List<Sport> _selectedSports;
  late List<String> _selectedLocations;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeControllers();
      _loadInitialData();
    });
  }

  /// Initializes controllers and local selections from current user state.
  void _initializeControllers() {
    final user = context.read<UserProvider>().user!;
    final base64Image = context.read<UserProvider>().userImageBase64;

    if (base64Image != null && base64Image.isNotEmpty) {
      try {
        _currentImageBytes = base64Decode(base64Image);
      } catch (_) {
        _currentImageBytes = null;
      }
    }

    _phoneController = TextEditingController(text: user.phoneNumber);
    _selectedSports = List.from(
      context.read<SportProvider>().sports.where(
            (sport) => user.sports.contains(sport.id),
      ),
    );
    _selectedLocations = List.from(user.locations);
  }

  /// Ensures the user is authenticated and loads the latest profile.
  Future<void> _loadInitialData() async {
    final authProvider = context.read<AuthProvider>();

    if (authProvider.userId != 0 && authProvider.token != null) {
      _setLoading(true);
      await context.read<UserProvider>().loadUser(authProvider.userId.toString());
      _setLoading(false);
    } else {
      if (mounted) Navigator.of(context).pushNamed('/login');
    }
  }

  /// Updates the local loading flag if the widget is mounted.
  void _setLoading(bool value) {
    if (mounted) setState(() => _isLoading = value);
  }

  /// Validates and persists profile changes, including optional image upload.
  Future<void> _handleSaveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final userId = authProvider.userId.toString();

    _setLoading(true);

    try {
      final success = await userProvider.updateUserProfile(userId, {
        'phoneNumber': _phoneController.text,
        'locations': _selectedLocations,
        'sports': _selectedSports.map((sport) => sport.id).toList(),
      });

      if (_imageUpdated && _newProfileImage != null) {
        await userProvider.updateUserImage(userId, _newProfileImage!);
      }

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perfil actualizado correctamente'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      }
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;

    if (_isLoading || user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: const CustomAppBar(
        title: 'Editar perfil',
        showBackButton: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfilePicture(
                user: user,
                base64Image: userProvider.userImageBase64,
                onImageSelected: (file, updated) {
                  _newProfileImage = file;
                  _imageUpdated = updated;
                },
              ),
              const SizedBox(height: 48),
              PhoneInput(controller: _phoneController),
              const SizedBox(height: 48),
              SportsSelector(
                selectedSports: _selectedSports,
                onSelectionChanged: (sports) =>
                    setState(() => _selectedSports = sports),
              ),
              const SizedBox(height: 32),
              LocationSelector(
                selectedLocations: _selectedLocations,
                onSelectionChanged: (locations) =>
                    setState(() => _selectedLocations = locations),
              ),
              const SizedBox(height: 64),
              SaveButton(onPressed: _handleSaveProfile),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
