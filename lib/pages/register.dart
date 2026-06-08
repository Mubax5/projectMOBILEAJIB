import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'auth_widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController();
  final _namaCabangController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiPasswordController = TextEditingController();
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _namaCabangController.dispose();
    _passwordController.dispose();
    _konfirmasiPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final email = _emailController.text.trim();
    final namaCabang = _namaCabangController.text.trim();
    final password = _passwordController.text;
    final konfirmasiPassword = _konfirmasiPasswordController.text;

    if (email.isEmpty ||
        namaCabang.isEmpty ||
        password.isEmpty ||
        konfirmasiPassword.isEmpty) {
      _showMessage('Semua data wajib diisi.');
      return;
    }

    if (password != konfirmasiPassword) {
      _showMessage('Konfirmasi kata sandi belum sama.');
      return;
    }

    setState(() => _loading = true);

    final result = await ApiService.register(
      email: email,
      namaCabang: namaCabang,
      password: password,
      konfirmasiPassword: konfirmasiPassword,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    _showMessage(result.message);

    if (result.success) {
      Navigator.pop(context);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 700;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 48 : 26,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isTablet ? 620 : 390),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BackToLoginLink(),
                      const SizedBox(height: 34),
                      AuthPanel(
                        title: 'Daftar',
                        children: [
                          AuthInput(
                            controller: _emailController,
                            hintText: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),
                          AuthInput(
                            controller: _namaCabangController,
                            hintText: 'Nama Cabang',
                            icon: Icons.person_outline,
                          ),
                          const SizedBox(height: 12),
                          AuthInput(
                            controller: _passwordController,
                            hintText: 'Kata Sandi',
                            icon: Icons.lock_outline,
                            obscureText: _hidePassword,
                            suffixIcon: _PasswordToggle(
                              hidePassword: _hidePassword,
                              onPressed: () {
                                setState(() {
                                  _hidePassword = !_hidePassword;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          AuthInput(
                            controller: _konfirmasiPasswordController,
                            hintText: 'Konfirmasi Kata Sandi',
                            icon: Icons.lock_outline,
                            obscureText: _hidePassword,
                          ),
                          const SizedBox(height: 28),
                          PrimaryButton(
                            label: 'Daftar',
                            loading: _loading,
                            onPressed: _register,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PasswordToggle extends StatelessWidget {
  const _PasswordToggle({
    required this.hidePassword,
    required this.onPressed,
  });

  final bool hidePassword;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 18,
      ),
    );
  }
}
