import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../layouts/auth_layout.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;
  String? _generalError;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _emailError = null;
      _passwordError = null;
      _generalError = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty) {
      setState(() => _emailError = "Email wajib diisi");
      return;
    }
    if (password.isEmpty) {
      setState(() => _passwordError = "Password wajib diisi");
      return;
    }

    setState(() => _isLoading = true);

    final result = await AuthService.instance.login(email, password);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == null) {
      context.go('/dashboard');
    } else {
      setState(() => _generalError = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: "Masuk",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: "Email",
              hintText: "Masukkan email",
              prefixIcon: const Icon(Icons.email_outlined),
              errorText: _emailError,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: "Password",
              hintText: "Masukkan password",
              prefixIcon: const Icon(Icons.lock_outline),
              errorText: _passwordError,
            ),
          ),
          if (_generalError != null) ...[
            const SizedBox(height: 10),
            Text(_generalError!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go('/forgot-password'),
              child: const Text("Lupa Password?", style: TextStyle(color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _login,
              child: _isLoading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text("Masuk"),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Belum punya akun?", style: TextStyle(color: AppColors.textSecondary)),
              TextButton(
                onPressed: () => context.go('/register'),
                child: const Text("Daftar"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
