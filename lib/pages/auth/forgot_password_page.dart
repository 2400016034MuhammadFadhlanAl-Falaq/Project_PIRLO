import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../layouts/auth_layout.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  String? _error;
  bool _success = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    setState(() => _error = null);

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _error = "Email wajib diisi");
      return;
    }

    setState(() => _isLoading = true);

    final result = await AuthService.instance.forgotPassword(email);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == null) {
      setState(() => _success = true);
    } else {
      setState(() => _error = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_success) {
      return AuthLayout(
        title: "Lupa Password",
        child: Column(
          children: [
            const SizedBox(height: 20),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, size: 40, color: AppColors.success),
            ),
            const SizedBox(height: 20),
            const Text(
              'Link reset password telah dikirim ke email Anda',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('Kembali ke Login'),
              ),
            ),
          ],
        ),
      );
    }

    return AuthLayout(
      title: "Lupa Password",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Masukkan email terdaftar untuk menerima tautan reset password.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: "Email",
              hintText: "Masukkan email",
              prefixIcon: const Icon(Icons.email_outlined),
              errorText: _error,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _reset,
              child: _isLoading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Kirim Link Reset'),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Kembali ke Login'),
          ),
        ],
      ),
    );
  }
}
