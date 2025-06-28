import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/screens/home_screen.dart';
import 'package:sportsmatch_plus/screens/register_screen.dart';
import 'package:sportsmatch_plus/widgets/full_height_form.dart';
import 'package:sportsmatch_plus/widgets/full_width.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _email = '';
  String _password = '';

  void _handleLogin(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(_email, _password);

    if (success) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    }
  }

  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu email';
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Por favor ingresa un email válido';
    }

    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu contraseña';
    }

    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: FullHeightForm(
          formKey: _formKey,
          body: Column(
            spacing: 32,
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(64),
                  child: Image.asset('assets/images/logo.png'),
                ),
              ),
              if (auth.errorMessage != null)
                Text(
                  auth.errorMessage!,
                  style: const TextStyle(color: AppColors.error),
                ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: _emailValidator,
                onChanged: (newValue) => _email = newValue,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Contraseña'),
                obscureText: true,
                validator: _passwordValidator,
                onChanged: (newValue) => _password = newValue,
              ),
            ],
          ),
          actions: Column(
            spacing: 16,
            children: [
              FullWidth(
                auth.isLoading
                    ? const CircularProgressIndicator()
                    : FilledButton(
                  onPressed: () => _handleLogin(context),
                  child: const Text('Iniciar sesión'),
                ),
              ),
              FullWidth(
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text('¿Todavía no tenés cuenta?'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
