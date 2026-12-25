import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/preferences_service.dart';
import '../../widgets/cvora_mark.dart';
import '../../widgets/primary_button.dart';
import 'create_account_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool loading = false;
  bool rememberMe = true;
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _restoreSavedEmail();
  }

  Future<void> _restoreSavedEmail() async {
    final remember = await PreferencesService.getRememberMe();
    final savedEmail = await PreferencesService.getSavedEmail();
    if (!mounted) return;
    setState(() {
      rememberMe = remember;
      if (savedEmail != null) email.text = savedEmail;
    });
  }

  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      msg('Enter email and password.');
      return;
    }
    setState(() => loading = true);
    try {
      await AuthService().login(email.text.trim(), password.text);
      await PreferencesService.setRememberMe(
        rememberMe,
        email: email.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) msg(e.message ?? 'Login failed.');
    } catch (e) {
      if (mounted) msg('Login failed: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // One-tap demo login. Credentials are supplied at build time and are never
  // stored in the source: --dart-define=DEMO_EMAIL=... --dart-define=DEMO_PASSWORD=...
  static const _demoEmail = String.fromEnvironment('DEMO_EMAIL');
  static const _demoPassword = String.fromEnvironment('DEMO_PASSWORD');
  Future<void> quickDemoLogin() async {
    email.text = _demoEmail;
    password.text = _demoPassword;
    await login();
  }

  void msg(String x) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(x)));

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const CvoraMark(size: 64),
            const SizedBox(height: 24),
            const Text(
              'Welcome back',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Log in to continue building your career profile.',
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: password,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => obscurePassword = !obscurePassword),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: rememberMe,
                      onChanged: (value) =>
                          setState(() => rememberMe = value ?? true),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => rememberMe = !rememberMe),
                      child: const Text('Remember me'),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                  ),
                  child: const Text('Forgot password?'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Login', onPressed: login, isLoading: loading),
            if (_demoEmail.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: loading ? null : quickDemoLogin,
                icon: const Icon(Icons.bolt_outlined, size: 18),
                label: const Text('Quick Demo Login'),
              ),
            ),
            ],
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateAccountScreen(),
                  ),
                ),
                child: const Text("Don't have an account? Sign up"),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
