import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../layouts/auth_layout.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _generalError;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
      _generalError = null;
    });

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty) { setState(() => _nameError = "Nama wajib diisi"); return; }
    if (email.isEmpty) { setState(() => _emailError = "Email wajib diisi"); return; }
    if (!email.contains('@')) { setState(() => _emailError = "Format email tidak valid"); return; }
    if (password.length < 8) { setState(() => _passwordError = "Password minimal 8 karakter"); return; }
    if (password != confirmPassword) { setState(() => _confirmError = "Konfirmasi password tidak sesuai"); return; }

    setState(() => _isLoading = true);
    final result = await AuthService.instance.register(name, email, password, confirmPassword);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registrasi berhasil"), backgroundColor: Colors.green),
      );
      context.go('/dashboard');
    } else {
      setState(() => _generalError = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: "Daftar Akun Baru",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: "Nama Lengkap",
              hintText: "Masukkan nama lengkap",
              prefixIcon: const Icon(Icons.person_outline),
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: 16),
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
              hintText: "Minimal 8 karakter",
              prefixIcon: const Icon(Icons.lock_outline),
              errorText: _passwordError,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: "Konfirmasi Password",
              hintText: "Ulangi password",
              prefixIcon: const Icon(Icons.lock_outline),
              errorText: _confirmError,
            ),
          ),
          if (_generalError != null) ...[
            const SizedBox(height: 10),
            Text(_generalError!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _register,
              child: _isLoading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text("Daftar Sekarang"),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Sudah punya akun?", style: TextStyle(color: AppColors.textSecondary)),
              TextButton(
                onPressed: () => context.go('/login'),
                child: const Text("Masuk"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
