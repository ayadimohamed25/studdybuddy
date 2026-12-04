import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/primary_button.dart';
import '../cubit/forgot_password_cubit.dart';
import '../cubit/forgot_password_state.dart';
import 'auth_layout.dart';
import 'auth_text_field.dart';

class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({super.key});

  /// Same text whether or not the account exists (AC9).
  static const String sentMessage =
      'If an account exists, a reset email was sent';

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordCubit>().submit(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (previous, current) =>
          previous != current && current.status == ForgotPasswordStatus.failure,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.errorMessage ?? ''))),
      builder: (context, state) {
        final loading = state.status == ForgotPasswordStatus.loading;
        final sent = state.status == ForgotPasswordStatus.sent;
        return AuthLayout(
          title: 'Reset your password',
          subtitle: "Enter your email and we'll send you a reset link.",
          showBackButton: true,
          children: [
            AuthTextField(
              controller: _email,
              label: 'Email',
              icon: Icons.mail_outline,
              errorText: state.emailError,
              enabled: !loading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: 'Send link',
              isLoading: loading,
              onPressed: _submit,
            ),
            if (sent) ...[
              const SizedBox(height: 16),
              const _SentMessage(),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go(AppRoutes.login),
                child: const Text('Back to sign in'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SentMessage extends StatelessWidget {
  const _SentMessage();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.mark_email_read_outlined, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ForgotPasswordForm.sentMessage,
                  style: TextStyle(color: colors.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
