import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/session_service.dart';
import 'auth_widgets.dart';
import 'dashboard.dart';
import 'forgot_password.dart';
import 'register.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _namaCabangController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _hidePassword = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedLogin();
  }

  @override
  void dispose() {
    _namaCabangController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedLogin() async {
    final savedLogin = await SessionService.loadSavedLogin();
    if (!mounted) return;

    setState(() {
      _rememberMe = savedLogin.rememberMe;
      _namaCabangController.text = savedLogin.namaCabang;
      _passwordController.text = savedLogin.password;
    });
  }

  Future<void> _login() async {
    final namaCabang = _namaCabangController.text.trim();
    final password = _passwordController.text;

    if (namaCabang.isEmpty || password.isEmpty) {
      _showMessage('Nama cabang dan kata sandi wajib diisi.');
      return;
    }

    setState(() => _loading = true);

    final result = await ApiService.login(
      namaCabang: namaCabang,
      password: password,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (!result.success) {
      _showMessage(result.message);
      return;
    }

    final user = result.data?['user'] as Map<String, dynamic>?;
    final email = user?['email']?.toString() ?? '';

    await SessionService.saveLogin(
      email: email,
      namaCabang: namaCabang,
      password: password,
      rememberMe: _rememberMe,
    );

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardPage(namaCabang: namaCabang),
      ),
    );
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
            final formWidth = isTablet ? 520.0 : 360.0;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 48 : 26,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: formWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Helaur!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Selamat Datang di SIMDA Ajib',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: isTablet ? 110 : 78,
                            height: isTablet ? 110 : 78,
                            child: Image.asset(
                              'assets/images/drop_mascot.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.water_drop_rounded,
                                  color: Color(0xFF64D3F1),
                                  size: 72,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(isTablet ? 34 : 24),
                        decoration: const BoxDecoration(
                          color: Color(0xFFC4ECF3),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(22),
                            topRight: Radius.circular(22),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Login',
                              style: TextStyle(
                                color: Color(0xFF2F3D92),
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 18),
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
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Checkbox(
                                    value: _rememberMe,
                                    activeColor: const Color(0xFF2F3D92),
                                    onChanged: (value) {
                                      setState(() {
                                        _rememberMe = value ?? false;
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Ingat saya',
                                  style: TextStyle(
                                    color: Color(0xFF658592),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            PrimaryButton(
                              label: 'Masuk',
                              loading: _loading,
                              onPressed: _login,
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                const Expanded(child: Divider()),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ForgotPasswordPage(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Lupa Sandi Akun',
                                    style: TextStyle(
                                      color: Color(0xFF2F3D92),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Expanded(child: Divider()),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: const [
                                Expanded(
                                  child: _SocialButton(
                                    icon: Icons.facebook_rounded,
                                    color: Color(0xFF1877F2),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: _SocialButton(
                                    label: 'G',
                                    color: Color(0xFFDB4437),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: _SocialButton(
                                    icon: Icons.apple,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  const Text(
                                    'Belum Punya Akun? ',
                                    style: TextStyle(
                                      color: Color(0xFF7A8E98),
                                      fontSize: 11,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const RegisterPage(),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Klik Untuk Daftar',
                                      style: TextStyle(
                                        color: Color(0xFF2F3D92),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    this.icon,
    this.label,
    required this.color,
  });

  final IconData? icon;
  final String? label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, size: 19, color: color)
          : Text(
              label ?? '',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
    );
  }
}
