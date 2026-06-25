import 'package:flutter/material.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../widgets/auth_widgets.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _viewModel = AuthViewModel();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 30, color: Color(0xFF1B1C1C)),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Terminar de registrarte',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1B1C1C)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 36),
                Text('Crea tu cuenta', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 10),
                Text(
                  'Unete a nuestra comunidad para descubrir estancias increibles.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 36),
                TextField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(labelText: 'NOMBRE COMPLETO', hintText: 'Nombre y apellidos'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'CORREO ELECTRONICO', hintText: 'nombre@ejemplo.com'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'TELEFONO', hintText: '70000000'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'CONTRASENA',
                    hintText: 'Minimo 8 caracteres',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: const Color(0xFF5D5F5F),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Te enviaremos una confirmacion por SMS o correo electronico.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Registrarse', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 32),
                const AuthDividerWithText(label: 'o'),
                const SizedBox(height: 32),
                AuthOutlineActionButton(icon: Icons.mail_outline, label: 'Continuar con Google', onPressed: () {}),
                const SizedBox(height: 24),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      Text(
                        'Ya tienes una cuenta?',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFF1B1C1C)),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Text(
                          'Iniciar sesion',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: const Color(0xFF1B1C1C),
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_fullNameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showMessage('Completa todos los campos.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _viewModel.register(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      _showMessage('Registro completado. Ya puedes iniciar sesion.');
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      _showMessage(_cleanErrorMessage(error.toString()));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _cleanErrorMessage(String message) {
    return message.replaceFirst('Exception: ', '').trim();
  }
}
