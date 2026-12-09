import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../../../core/ui/error_message.dart';
import '../state/auth_notifier.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<AuthNotifier>().signIn(_username.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final error = auth.error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Trip Planner',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Env.useFakes
                          ? 'Demo account: demo / demo'
                          : 'Test account: emilys / emilyspass',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    _usernameField(),
                    const SizedBox(height: 12),
                    _passwordField(),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        messageFor(error),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _submitButton(auth.isBusy),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _usernameField() => TextFormField(
    controller: _username,
    decoration: const InputDecoration(
      labelText: 'Username',
      border: OutlineInputBorder(),
    ),
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.username],
    onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    validator: (value) =>
        (value == null || value.trim().isEmpty) ? 'Enter your username' : null,
  );

  Widget _passwordField() => TextFormField(
    controller: _password,
    obscureText: _obscure,
    decoration: InputDecoration(
      labelText: 'Password',
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    ),
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.password],
    onFieldSubmitted: (_) => _submit(),
    onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    validator: (value) =>
        (value == null || value.length < 4) ? 'At least 4 characters' : null,
  );

  Widget _submitButton(bool busy) => FilledButton(
    onPressed: busy ? null : _submit,
    child: busy
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Sign in'),
  );
}
