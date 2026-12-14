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

/// Register: nickname, email, password and confirm password.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Kept while the page is open, also when the phone turns.
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  late final viewModel = AuthViewModel(context.read<AuthRepository>());

  @override
  void dispose() {
    _nicknameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    viewModel.dispose();
    super.dispose(); // always last
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return; // show the errors
    final bool ok = await viewModel.register(
      _emailController.text.trim(),
      _passwordController.text,
      _nicknameController.text,
    );
    // mounted: the page may be gone after the wait.
    if (ok && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    // The eye button, used by both password fields.
    final Widget eyeButton = IconButton(
      icon: Icon(
        viewModel.obscurePassword
            ? Icons.visibility_rounded
            : Icons.visibility_off_rounded,
      ),
      onPressed: viewModel.togglePasswordVisibility,
    );

    return Scaffold(
      // Same pink as the page, so only the back arrow shows.
      appBar: AppBar(
        backgroundColor: context.colors.primaryContainer,
        foregroundColor: context.colors.onPrimaryContainer,
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          return AuthLayout(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Join the arena', style: context.textStyles.headlineSmall),
                  SizedBox(height: spacing.xs),
                  Text(
                    'Create your account to start playing',
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  TextFormField(
                    controller: _nicknameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nickname',
                      helperText: '3–15 characters',
                      prefixIcon: Icon(Icons.badge_rounded),
                    ),
                    validator: Validators.validateNickname,
                  ),
                  SizedBox(height: spacing.md),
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
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      helperText: 'At least 6 characters',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: eyeButton,
                    ),
                    validator: Validators.validatePassword,
                  ),
                  SizedBox(height: spacing.md),
                  TextFormField(
                    controller: _confirmController,
                    obscureText: viewModel.obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Confirm password',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: eyeButton,
                    ),
                    // Compares with what is typed in the first password box.
                    validator: (value) => Validators.validateConfirmPassword(
                      value,
                      _passwordController.text,
                    ),
                  ),
                  SizedBox(height: spacing.lg),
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
                    label: 'Sign up',
                    isLoading: viewModel.isLoading,
                    onPressed: _signUp,
                  ),
                  SizedBox(height: spacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: context.textStyles.bodyMedium,
                      ),
                      TextButton(
                        // Back to Login (Register was opened with push).
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Log in'),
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
