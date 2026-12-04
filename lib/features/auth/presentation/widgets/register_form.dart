import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/primary_button.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import 'auth_layout.dart';
import 'auth_text_field.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<RegisterCubit>().submit(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      confirmPassword: _confirm.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listenWhen: (previous, current) =>
          previous != current && current.status == RegisterStatus.failure,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(state.errorMessage ?? ''))),
      builder: (context, state) {
        final loading = state.status == RegisterStatus.loading;
        return AuthLayout(
          title: 'Create your account',
          subtitle: 'Keep your notes by subject and study them with AI.',
          children: [
            AutofillGroup(
              child: Column(
                children: [
                  AuthTextField(
                    controller: _name,
                    label: 'Name',
                    icon: Icons.person_outline,
                    errorText: state.nameError,
                    enabled: !loading,
                    keyboardType: TextInputType.name,
                    autofillHints: const [AutofillHints.name],
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _email,
                    label: 'Email',
                    icon: Icons.mail_outline,
                    errorText: state.emailError,
                    enabled: !loading,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _password,
                    label: 'Password (at least 8 characters)',
                    icon: Icons.lock_outline,
                    errorText: state.passwordError,
                    enabled: !loading,
                    isPassword: true,
                    autofillHints: const [AutofillHints.newPassword],
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _confirm,
                    label: 'Confirm password',
                    icon: Icons.lock_outline,
                    errorText: state.confirmPasswordError,
                    enabled: !loading,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: 'Create account',
              isLoading: loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Already have an account?'),
                TextButton(
                  onPressed: loading ? null : () => context.go(AppRoutes.login),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
