import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/screens/home_screen.dart';
import 'package:sportsmatch_plus/screens/register_screen.dart';
import 'package:sportsmatch_plus/widgets/full_height_form.dart';
import 'package:sportsmatch_plus/widgets/full_width.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(padding: const EdgeInsets.all(32), child: _LoginForm()),
    );
  }
}

class _LoginForm extends StatefulWidget {
  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _email = '';
  String _password = '';

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      debugPrint('Logged in with email=$_email, password=$_password');

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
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
    return FullHeightForm(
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
              onPressed: _handleLogin,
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
    );
  }
}
