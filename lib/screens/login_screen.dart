import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../utils/app_strings.dart';
import '../utils/validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  bool _isSendingReset = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin(String role) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.tr('enter_both')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _authService.login(email, password, role);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (user != null) {
        if (role == 'Security Personnel') {
          Navigator.pushReplacementNamed(context, '/security_dashboard');
        } else if (role == 'Administrator') {
          Navigator.pushReplacementNamed(context, '/admin_dashboard');
        } else {
          Navigator.pushReplacementNamed(context, '/user_dashboard');
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _handlePasswordReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.tr('enter_email_first')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (!isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.tr('email_invalid')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSendingReset = true);
    try {
      await _authService.sendPasswordResetEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.tr('reset_sent')),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'invalid-email' => AppStrings.tr('email_invalid'),
        'user-not-found' => AppStrings.tr('reset_user_not_found'),
        'operation-not-allowed' => AppStrings.tr('reset_disabled'),
        'too-many-requests' => AppStrings.tr('reset_too_many'),
        'network-request-failed' => AppStrings.tr('reset_network_error'),
        _ => error.message ?? AppStrings.tr('reset_failed'),
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSendingReset = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final passedRole = ModalRoute.of(context)?.settings.arguments as String?;
    final String role =
        kIsWeb
            ? 'Administrator'
            : (passedRole == 'Security Personnel'
                ? 'Security Personnel'
                : 'OKU User');

    final String localizedRole =
        role == 'Security Personnel'
            ? AppStrings.tr('security')
            : role == 'Administrator'
            ? AppStrings.tr('admin')
            : AppStrings.tr('oku_user');

    return Scaffold(
      appBar:
          kIsWeb
              ? null
              : AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: const Color(0xFF0D47A1),
                actions: const [
                  LanguageToggleButton(textColor: Color(0xFF0D47A1)),
                ],
              ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    Icon(
                      role == 'Security Personnel'
                          ? Icons.security
                          : role == 'Administrator'
                          ? Icons.admin_panel_settings
                          : Icons.person,
                      size: 80,
                      color:
                          role == 'Security Personnel'
                              ? Colors.orange
                              : role == 'Administrator'
                              ? Colors.red
                              : const Color(0xFF0D47A1),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      kIsWeb
                          ? AppStrings.tr('admin_portal')
                          : '${AppStrings.tr('login_as')} $localizedRole',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D47A1),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.tr('enter_credentials'),
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 30),
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textCapitalization: TextCapitalization.none,
                              autocorrect: false,
                              decoration: InputDecoration(
                                labelText: AppStrings.tr('email'),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.email),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              onSubmitted:
                                  (_) => _isLoading ? null : _handleLogin(role),
                              decoration: InputDecoration(
                                labelText: AppStrings.tr('password'),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                prefixIcon: const Icon(Icons.lock),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                  onPressed:
                                      () => setState(
                                        () =>
                                            _obscurePassword =
                                                !_obscurePassword,
                                      ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed:
                                    _isSendingReset
                                        ? null
                                        : _handlePasswordReset,
                                child: Text(
                                  AppStrings.tr(
                                    _isSendingReset
                                        ? 'reset_sending'
                                        : 'forgot_password',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed:
                                    _isLoading
                                        ? null
                                        : () => _handleLogin(role),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0D47A1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child:
                                    _isLoading
                                        ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                        : Text(
                                          '${AppStrings.tr('login_as').toUpperCase()} ${localizedRole.toUpperCase()}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.white,
                                          ),
                                        ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!kIsWeb && role == 'OKU User') ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(AppStrings.tr('no_account')),
                          TextButton(
                            onPressed:
                                () => Navigator.pushNamed(context, '/register'),
                            child: Text(AppStrings.tr('register_here')),
                          ),
                        ],
                      ),
                    ],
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
