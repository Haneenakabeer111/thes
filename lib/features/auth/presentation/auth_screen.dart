import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../presentation/auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  String _name = '';
  String _email = '';
  String _phone = '';
  String _password = '';
  String _confirmPassword = '';

  void _toggleMode() {
    ref.read(authControllerProvider.notifier).clearError();
    setState(() {
      _isLogin = !_isLogin;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_isLogin) {
      await ref.read(authControllerProvider.notifier).login(
            email: _email,
            password: _password,
          );
    } else {
      if (_password != _confirmPassword) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Passwords do not match.')),
        );
        return;
      }
      await ref.read(authControllerProvider.notifier).signup(
            name: _name,
            email: _email,
            phone: _phone,
            password: _password,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      final previousUser = previous?.user;
      final currentUser = next.user;

      if (next.error != null && next.error != previous?.error && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }

      if (previousUser == null && currentUser != null && mounted) {
        final message = _isLogin ? 'Logged in successfully.' : 'Account created successfully.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        context.go(currentUser.isAdmin ? '/admin' : '/dashboard');
      }
    });

    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0E2F25),
              Color(0xFF0F3B2F),
              Color(0xFF1C5E4A),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 20),
                    ),
                  ],
                  border: Border.all(color: AppColors.sage200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLogin ? 'Welcome back' : 'Create your account',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isLogin
                          ? 'Log in to keep tracking your health journey.'
                          : 'Sign up to securely keep your health information in one place.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.sage600,
                          ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: _isLogin ? null : _toggleMode,
                            style: TextButton.styleFrom(
                              backgroundColor: _isLogin ? AppColors.sage500 : AppColors.sage50,
                              foregroundColor: _isLogin ? Colors.white : AppColors.sage700,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('Log in'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextButton(
                            onPressed: _isLogin ? _toggleMode : null,
                            style: TextButton.styleFrom(
                              backgroundColor: !_isLogin ? AppColors.sage500 : AppColors.sage50,
                              foregroundColor: !_isLogin ? Colors.white : AppColors.sage700,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('Sign up'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (!_isLogin)
                            TextFormField(
                              decoration: const InputDecoration(labelText: 'Full name'),
                              validator: (value) => Validators.name(value ?? ''),
                              onSaved: (value) => _name = value ?? '',
                              onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
                            ),
                          if (!_isLogin) const SizedBox(height: 14),
                          if (!_isLogin)
                            TextFormField(
                              decoration: const InputDecoration(labelText: 'Phone number'),
                              validator: (value) => Validators.phone(value ?? ''),
                              onSaved: (value) => _phone = value ?? '',
                              onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
                            ),
                          if (!_isLogin) const SizedBox(height: 14),
                          TextFormField(
                            decoration: const InputDecoration(labelText: 'Email'),
                            validator: (value) => Validators.email(value ?? ''),
                            keyboardType: TextInputType.emailAddress,
                            onSaved: (value) => _email = value ?? '',
                            onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            decoration: const InputDecoration(labelText: 'Password'),
                            obscureText: true,
                            validator: (value) => Validators.password(value ?? ''),
                            onSaved: (value) => _password = value ?? '',
                            onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
                          ),
                          if (!_isLogin) const SizedBox(height: 14),
                          if (!_isLogin)
                            TextFormField(
                              decoration: const InputDecoration(labelText: 'Confirm password'),
                              obscureText: true,
                              validator: (value) => Validators.password(value ?? ''),
                              onSaved: (value) => _confirmPassword = value ?? '',
                              onChanged: (_) => ref.read(authControllerProvider.notifier).clearError(),
                            ),
                        ],
                      ),
                    ),
                    if (authState.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                          ),
                          child: Text(
                            authState.error!,
                            style: const TextStyle(color: AppColors.danger, fontSize: 12),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: authState.isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.sage600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: authState.isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(_isLogin ? 'Log in' : 'Sign up'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
