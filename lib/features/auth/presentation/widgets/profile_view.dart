import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/app_user.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import 'auth_text_field.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _name = TextEditingController();
  final _email = TextEditingController();

  /// Fields are filled once, on first load, so later states never overwrite
  /// what the user is typing.
  bool _fieldsFilled = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _fillFields(AppUser user) {
    _fieldsFilled = true;
    _name.text = user.displayName;
    _email.text = user.email;
  }

  void _listener(BuildContext context, ProfileState state) {
    final user = state.user;
    if (!_fieldsFilled && user != null) _fillFields(user);

    final message = switch (state.status) {
      ProfileStatus.saved => 'Name saved',
      ProfileStatus.actionFailure => state.errorMessage,
      _ => null,
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: BlocConsumer<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _listener,
          builder: (context, state) {
            final user = state.user;
            if (user == null) {
              return state.status == ProfileStatus.loadFailure
                  ? _LoadError(message: state.errorMessage ?? '')
                  : const Center(child: CircularProgressIndicator());
            }
            return _ProfileForm(
              user: user,
              name: _name,
              email: _email,
              nameError: state.nameError,
              saving: state.status == ProfileStatus.saving,
            );
          },
        ),
      ),
    );
  }
}

class _ProfileForm extends StatelessWidget {
  const _ProfileForm({
    required this.user,
    required this.name,
    required this.email,
    required this.nameError,
    required this.saving,
  });

  final AppUser user;
  final TextEditingController name;
  final TextEditingController email;
  final String? nameError;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final initialSource = user.displayName.isNotEmpty
        ? user.displayName
        : user.email;
    final initial = initialSource.isEmpty
        ? '?'
        : initialSource[0].toUpperCase();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest,
                    shape: BoxShape.circle,
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: Text(
                      initial,
                      style: textTheme.headlineLarge?.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest,
                  borderRadius: AppTheme.cardRadius,
                  boxShadow: AppTheme.softShadow,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthTextField(
                        controller: name,
                        label: 'Name',
                        icon: Icons.person_outline,
                        errorText: nameError,
                        enabled: !saving,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (value) => cubit.save(value),
                      ),
                      const SizedBox(height: 16),
                      AuthTextField(
                        controller: email,
                        label: 'Email (cannot be changed)',
                        icon: Icons.mail_outline,
                        readOnly: true,
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Save',
                        isLoading: saving,
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          cubit.save(name.text);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: saving ? null : cubit.signOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  backgroundColor: colors.errorContainer.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: context.read<ProfileCubit>().load,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
