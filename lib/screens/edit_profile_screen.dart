import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:sportsmatch_plus/widgets/custom_app_bar.dart';
import 'package:sportsmatch_plus/widgets/location_selector.dart';
import 'package:sportsmatch_plus/widgets/phone_input.dart';
import 'package:sportsmatch_plus/widgets/save_button.dart';
import 'package:sportsmatch_plus/widgets/sports_selector.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _ProfilePicture extends StatelessWidget {
  final User user;
  const _ProfilePicture({required this.user});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 70,
            backgroundColor: Colors.grey[400],
            child: user.profileImageUrl != null
                ? ClipOval(
              child: Image.network(
                user.profileImageUrl!,
                width: 140,
                height: 140,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Text(
                  user.initials,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            )
                : Text(
              user.initials,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = true;

  //late final TextEditingController _firstNameController;
  //late final TextEditingController _lastNameController;
  //late final TextEditingController _emailController;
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

  void _initializeControllers() {
    final user = context.read<UserProvider>().user!;
    //_firstNameController = TextEditingController(text: user.firstName);
    //_lastNameController = TextEditingController(text: user.lastName);
    //_emailController = TextEditingController(text: user.email);
    _phoneController = TextEditingController(text: user.phoneNumber);
    _selectedSports = List.from(context.read<SportProvider>().sports
        .where((sport) => user.sports.contains(sport.id)));
    _selectedLocations = List.from(user.locations);
  }

  Future<void> _loadInitialData() async {
    final authProvider = context.read<AuthProvider>();

    if (authProvider.userId != 0 && authProvider.token != null) {
      _setLoading(true);
      await context.read<UserProvider>().loadUser(authProvider.userId.toString());
      _setLoading(false);
    } else {
      if (mounted) {
        Navigator.of(context).pushNamed('/login');
      }
    }
  }

  void _setLoading(bool value) {
    if (mounted) {
      setState(() => _isLoading = value);
    }
  }

  Future<void> _handleSaveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();

    final success = await userProvider.updateUserProfile(
      authProvider.userId.toString(),
      {
        'phoneNumber': _phoneController.text,
        'locations': _selectedLocations,
        'sports': _selectedSports.map((sport) => sport.id).toList(),
      },
    );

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
  }

  @override
  void dispose() {
    //_firstNameController.dispose();
    //_lastNameController.dispose();
    //_emailController.dispose();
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
              _ProfilePicture(user: user),
              const SizedBox(height: 48),
              PhoneInput(controller: _phoneController),
              const SizedBox(height: 48),
              SportsSelector(
                selectedSports: _selectedSports,
                onSelectionChanged: (sports) => setState(() => _selectedSports = sports),
              ),
              const SizedBox(height: 32),
              LocationSelector(
                selectedLocations: _selectedLocations,
                onSelectionChanged: (locations) => setState(() => _selectedLocations = locations),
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

