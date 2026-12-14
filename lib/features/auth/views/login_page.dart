import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../repositories/auth_repository.dart';
import '../validators.dart';
import '../viewmodels/auth_view_model.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_submit_button.dart';

/// Login: email + password, or continue as guest.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Created once and kept while the page is open, also when the phone
  // turns: only the layout below changes, so typed text is not lost.
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final viewModel = AuthViewModel(context.read<AuthRepository>());

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    viewModel.dispose();
    super.dispose(); // always last
  }

  Future<void> _logIn() async {
    if (!_formKey.currentState!.validate()) return; // show the errors
    final bool ok = await viewModel.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    // mounted: the page may be gone after the wait.
    if (ok && mounted) context.go(AppRoutes.home);
  }

  Future<void> _continueAsGuest() async {
    final bool ok = await viewModel.continueAsGuest();
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Scaffold(
      // Redraws when the view-model calls notifyListeners().
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          return AuthLayout(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Welcome back!', style: context.textStyles.headlineSmall),
                  SizedBox(height: spacing.xs),
                  Text(
                    'Log in to keep your streak going',
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_rounded),
                    ),
                    validator: Validators.validateEmail,
                  ),
                  SizedBox(height: spacing.md),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: viewModel.obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          viewModel.obscurePassword
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                        ),
                        onPressed: viewModel.togglePasswordVisibility,
                      ),
                    ),
                    validator: Validators.validatePassword,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.forgotPassword),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  // The last error from Firebase, in red, until the next try.
                  if (viewModel.errorMessage != null) ...[
                    Text(
                      viewModel.errorMessage!,
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                  ],
                  AuthSubmitButton(
                    label: 'Log in',
                    isLoading: viewModel.isLoading,
                    onPressed: _logIn,
                  ),
                  SizedBox(height: spacing.md),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: spacing.sm),
                        child: Text('or', style: context.textStyles.bodySmall),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  TextButton(
                    // Off while signing in, so it can't run twice.
                    onPressed: viewModel.isLoading ? null : _continueAsGuest,
                    child: const Text('Continue as guest'),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: context.textStyles.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.register),
                        child: const Text('Sign up'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
