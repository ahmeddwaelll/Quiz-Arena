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

/// Password recovery: type your email, then see "Check your inbox".
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  // Kept while the page is open, also when the phone turns.
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final viewModel = AuthViewModel(context.read<AuthRepository>());

  @override
  void dispose() {
    _emailController.dispose();
    viewModel.dispose();
    super.dispose(); // always last
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return; // show the errors
    // When it works, resetEmailSent = true: the page swaps by itself.
    await viewModel.sendResetLink(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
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
            // Fades from the form to the success view.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: viewModel.resetEmailSent
                  ? _buildSuccess(context)
                  : _buildForm(context),
            ),
          );
        },
      ),
    );
  }

  /// View 1: email box + Send button.
  Widget _buildForm(BuildContext context) {
    final spacing = context.spacing;

    // _formKey also tells AnimatedSwitcher "this is the form view".
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Forgot password?', style: context.textStyles.headlineSmall),
          SizedBox(height: spacing.xs),
          Text(
            "We'll send you a link to reset it",
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: spacing.lg),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_rounded),
            ),
            validator: Validators.validateEmail,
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
            label: 'Send reset link',
            isLoading: viewModel.isLoading,
            onPressed: _send,
          ),
        ],
      ),
    );
  }

  /// View 2: "Check your inbox" + Back to login.
  Widget _buildSuccess(BuildContext context) {
    final spacing = context.spacing;

    return Column(
      key: const ValueKey('success'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.mark_email_read_rounded,
          size: 64,
          color: context.colors.tertiary,
        ),
        SizedBox(height: spacing.md),
        Text(
          'Check your inbox',
          textAlign: TextAlign.center,
          style: context.textStyles.headlineSmall,
        ),
        SizedBox(height: spacing.xs),
        Text(
          'We sent a link to ${_emailController.text}',
          textAlign: TextAlign.center,
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: spacing.lg),
        ElevatedButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const Text('Back to login'),
        ),
      ],
    );
  }
}
