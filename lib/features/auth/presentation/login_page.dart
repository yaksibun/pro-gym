import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/auth/auth_cubit.dart';
import '../../../app/di/injection.dart';
import '../../../app/locale/language_switch.dart';
import '../../../core/error/failure.dart';
import '../../../core/l10n/l10n_x.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../../l10n/app_localizations.dart';
import 'login_cubit.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => context.read<LoginCubit>().submit(email: _email.text, password: _password.text);

  static String _message(AppLocalizations l, Failure failure) => switch (failure) {
        AuthFailure(reason: AuthFailureReason.invalidCredentials) => l.loginInvalid,
        AuthFailure(reason: AuthFailureReason.notAdmin) => l.loginNotAdmin,
        AuthFailure(reason: AuthFailureReason.schemaMissing) => l.loginSchemaMissing,
        _ => l.loginNetwork,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // A saved session that failed to restore explains itself here too.
    final startupFailure = switch (context.watch<AuthCubit>().state) {
      AuthSignedOut(:final failure) => failure,
      _ => null,
    };

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<LoginCubit, LoginState>(
          listenWhen: (p, c) => c.admin != null && p.admin != c.admin,
          listener: (context, state) => context.read<AuthCubit>().signedIn(state.admin!),
          builder: (context, state) {
            final failure = state.failure ?? (state.submitting ? null : startupFailure);
            return Stack(
              children: [
                const Positioned(top: 16, right: 16, child: LanguageSwitch(onDark: false)),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(child: BrandLogo(onDark: false, height: 40)),
                            const SizedBox(height: 32),
                            Text(l.loginTitle, style: Theme.of(context).textTheme.headlineMedium),
                            const SizedBox(height: 4),
                            Text(l.loginSubtitle, style: const TextStyle(color: AppColors.muted, fontSize: 15)),
                            const SizedBox(height: 24),
                            Text(l.emailLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _email,
                              enabled: !state.submitting,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email, AutofillHints.username],
                            ),
                            const SizedBox(height: 14),
                            Text(l.passwordLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _password,
                              enabled: !state.submitting,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                suffixIcon: IconButton(
                                  tooltip: l.showPassword,
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                ),
                              ),
                            ),
                            if (failure != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _message(l, failure),
                                style: TextStyle(color: StatusTone.danger.fg, fontWeight: FontWeight.w600),
                              ),
                            ],
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: state.submitting ? null : _submit,
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                              child: state.submitting
                                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                                  : Text(l.loginButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Shown for a moment while a saved session is restored.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandLogo(onDark: false, height: 40),
              SizedBox(height: 24),
              CircularProgressIndicator(),
            ],
          ),
        ),
      );
}
