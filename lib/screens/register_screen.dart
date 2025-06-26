import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/screens/login_screen.dart';
import 'package:sportsmatch_plus/widgets/date_form_field.dart';
import 'package:sportsmatch_plus/widgets/full_height_form.dart';
import 'package:sportsmatch_plus/widgets/full_width.dart';
import 'package:sportsmatch_plus/widgets/simple_scroll_view.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: _RegisterForm()));
  }
}

class _RegisterForm extends StatefulWidget {
  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();

  String? _firstName;
  String? _lastName;
  String? _email;
  DateTime? _birthDate;
  String? _phoneNumber;
  String? _password;

  void _handleRegister() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro exitoso. Ahora puedes iniciar sesión.'),
          backgroundColor: Colors.green,
        ),
      );

      debugPrint(
        'Registered with firstName=$_firstName, lastName=$_lastName, email=$_email, birthDate=$_birthDate, phoneNumber=$_phoneNumber, password=$_password',
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  String? _firstNameValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu nombre';
    }

    if (value.length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }

    return null;
  }

  String? _lastNameValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu apellido';
    }

    if (value.length < 2) {
      return 'El apellido debe tener al menos 2 caracteres';
    }

    return null;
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

  String? _birthDateValidator(DateTime? value) {
    if (value == null) {
      return 'Ingrese una fecha';
    }

    return null;
  }

  String? _phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa tu número de teléfono';
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa una contraseña';
    }
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return null;
  }

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor confirma tu contraseña';
    }
    if (value != _password) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: FullHeightForm(
        formKey: _formKey,
        spacing: 64,
        body: Column(
          spacing: 32,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 10),
                child: const Text(
                  'SportsMatch+',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                  ), // Reducido font size
                ),
              ),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: _firstNameValidator,
              onChanged: (newValue) => _firstName = newValue,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Apellido'),
              validator: _lastNameValidator,
              onChanged: (newValue) => _lastName = newValue,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: _emailValidator,
              onChanged: (newValue) => _email = newValue,
            ),
            DateFormField(
              labelText: 'Fecha de nacimiento',
              lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
              firstDate: DateTime.now().subtract(
                const Duration(days: 365 * 100),
              ),
              validator: _birthDateValidator,
              onChanged: (newValue) => _birthDate = newValue,
            ),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Número de teléfono',
              ),
              keyboardType: TextInputType.phone,
              validator: _phoneValidator,
              onChanged: (newValue) => _phoneNumber = newValue,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Contraseña'),
              obscureText: true,
              validator: _passwordValidator,
              onChanged: (newValue) => _password = newValue,
            ),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Confirmar contraseña',
              ),
              obscureText: true,
              validator: _confirmPasswordValidator,
            ),
          ],
        ),
        actions: Column(
          spacing: 16,
          children: [
            FullWidth(
              FilledButton(
                onPressed: _handleRegister,
                child: const Text('Registrarse'),
              ),
            ),
            FullWidth(
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                child: const Text('¿Ya tenés cuenta?'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
