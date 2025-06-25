import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/screens/register_screen.dart';
import 'package:sportsmatch_plus/widgets/full_width.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(padding: EdgeInsetsGeometry.all(32), child: _LoginForm()),
    );
  }
}

class _LoginForm extends StatefulWidget {
  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            spacing: 32,
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsetsGeometry.all(64),
                  child: Image.asset('assets/images/logo.png'),
                ),
              ),
              TextFormField(decoration: InputDecoration(labelText: 'Email')),
              TextFormField(
                decoration: InputDecoration(labelText: 'Contraseña'),
              ),
            ],
          ),
          Column(
            spacing: 16,
            children: [
              FullWidth(
                FilledButton(
                  onPressed: () {},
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
        ],
      ),
    );
  }
}
