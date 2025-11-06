import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sportsmatch_plus/constants/route_names.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/widgets/full_height_form.dart';
import 'package:sportsmatch_plus/widgets/full_width.dart';
import 'package:sportsmatch_plus/theme/app_colors.dart';
import 'package:logging/logging.dart';

/// Sign-in screen that authenticates the user and optionally redirects to
/// a provided path after successful login.
class LoginScreen extends StatefulWidget {
  final String? redirectPath;
  
  const LoginScreen({super.key, this.redirectPath});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Logger _logger = Logger('LoginScreen');

  String _email = '';
  String _password = '';

  bool _isLoading = false;

  /// Validates the form and attempts to log in via [AuthProvider].
  /// On success, redirects to [redirectPath] if present, otherwise home.
  void _handleLogin(BuildContext context) async {
    _logger.info('Intentando iniciar sesión con email: $_email');
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    _logger.info('Formulario válido, enviando datos de inicio de sesión');
    final authProvider = context.read<AuthProvider>();

    _logger.info('Datos de inicio de sesión: Email: $_email, Contraseña: $_password');

    final success = await authProvider.login(_email, _password);

    setState(() => _isLoading = false);
    _logger.info('Inicio de sesión ${success ? 'exitoso' : 'fallido'}');

    if (success) {
      if (mounted) {
        _logger.info('Redirigiendo a la pantalla de inicio');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inicio de sesión exitoso.'),
            backgroundColor: AppColors.successDark,
          ),
        );
        // Redirigir a la ruta original si existe y es válida, sino al home
        final redirectPath = widget.redirectPath;
        if (redirectPath != null && 
            redirectPath.isNotEmpty && 
            redirectPath != '/' && 
            redirectPath != '/login' && 
            redirectPath != '/register') {
          // Usar goNamed si es una ruta nombrada, sino usar go
          try {
            context.go(redirectPath);
          } catch (e) {
            _logger.warning('Error al redirigir a $redirectPath, usando home: $e');
            context.go('/home');
          }
        } else {
          context.go('/home');
        }
      }
    } else {
      _logger.warning('Error al iniciar sesión: ${authProvider.errorMessage}');
      if (mounted) {
        _logger.warning('Mostrando mensaje de error al usuario');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Error al iniciar sesión'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Basic email validation.
  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu email';
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Por favor ingresa un email válido';
    }

    return null;
  }

  /// Basic password validation (min length 6).
  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu contraseña';
    }

    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }

    return null;
  }

  /// Builds the login form with email and password fields and submit button.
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
                FilledButton(
                  onPressed: _isLoading ? null : () => _handleLogin(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.loadingIndicator,
                    ),
                  )
                      : const Text('Iniciar sesión'),
                ),
              ),
              FullWidth(
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => context.goNamed(RouteNames.register),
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
