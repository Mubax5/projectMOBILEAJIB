import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/session_service.dart';
import 'auth_widgets.dart';
import 'login.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.token});

  final String token;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _passwordController = TextEditingController();
  final _konfirmasiPasswordController = TextEditingController();
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _konfirmasiPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    final password = _passwordController.text;
    final konfirmasiPassword = _konfirmasiPasswordController.text;

    if (widget.token.isEmpty) {
      _showMessage('Token reset tidak ditemukan. Buka link dari email.');
      return;
    }

    if (password.isEmpty || konfirmasiPassword.isEmpty) {
      _showMessage('Kata sandi baru wajib diisi.');
      return;
    }

    if (password != konfirmasiPassword) {
      _showMessage('Konfirmasi kata sandi belum sama.');
      return;
    }

    setState(() => _loading = true);

    final result = await ApiService.resetPassword(
      token: widget.token,
      password: password,
      konfirmasiPassword: konfirmasiPassword,
    );

    if (!mounted) return;
    setState(() => _loading = false);
    _showMessage(result.message);

    if (result.success) {
      await SessionService.updateSavedPassword(password);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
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
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginPage()),
                            (route) => false,
                          );
                        },
                        icon: const Icon(Icons.chevron_left_rounded, size: 18),
                        label: const Text('Kembali ke Login'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 34),
                      AuthPanel(
                        title: 'Reset Password',
                        children: [
                          AuthInput(
                            controller: _passwordController,
                            hintText: 'Kata Sandi',
                            icon: Icons.lock_outline,
                            obscureText: _hidePassword,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _hidePassword = !_hidePassword;
                                });
                              },
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                              ),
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
                            label: 'Reset Password',
                            loading: _loading,
                            onPressed: _resetPassword,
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
