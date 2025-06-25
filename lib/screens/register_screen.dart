import 'package:flutter/material.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:sportsmatch_plus/screens/login_screen.dart';
import 'package:sportsmatch_plus/widgets/full_width.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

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
    var theme = Theme.of(context);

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
                  padding: EdgeInsetsGeometry.directional(top: 30),
                  child: Text(
                    'SportsMatch+',
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              TextFormField(decoration: InputDecoration(labelText: 'Nombre')),
              TextFormField(decoration: InputDecoration(labelText: 'Apellido')),
              TextFormField(decoration: InputDecoration(labelText: 'Email')),
              InputDatePickerFormField(
                firstDate: DateTime.now().subtract(Duration(days: 365 * 100)),
                lastDate: DateTime.now(),
                fieldLabelText: 'Fecha de nacimiento',
              ),
              Container(
                decoration: BoxDecoration(
                  border: BoxBorder.all(color: theme.dividerColor),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: InternationalPhoneNumberInput(
                  onInputChanged: null,
                  inputBorder: OutlineInputBorder(borderSide: BorderSide.none),
                  hintText: 'Número de teléfono',
                ),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Contraseña'),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Confirmar contraseña'),
              ),
            ],
          ),
          Column(
            spacing: 16,
            children: [
              FullWidth(
                FilledButton(
                  onPressed: () {},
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
        ],
      ),
    );
  }
}
