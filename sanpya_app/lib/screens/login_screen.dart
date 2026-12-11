import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/auth_service.dart';
import '../widgets/brand_mark.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  /// Mirrors the web's admin-controlled `registration_enabled` setting, so the
  /// Sign Up affordance is hidden rather than leading to a rejected form.
  /// Defaults to true so the button is never missing while the check runs.
  bool _registrationEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadRegistrationFlag();
  }

  Future<void> _loadRegistrationFlag() async {
    final enabled = await AuthService().registrationEnabled();
    if (!mounted) return;
    setState(() => _registrationEnabled = enabled);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await AuthService().login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        setState(() => _errorMessage = tr('invalid_credentials'));
      }
    } catch (e) {
      // ApiException.toString() is already the server's own message.
      if (mounted) {
        setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppConstants.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            child: Column(
              children: [
                const SizedBox(height: 24),
                const BrandMark(size: 78),
                const SizedBox(height: 18),
                Text(
                  tr('welcome_back'),
                  textAlign: TextAlign.center,
                  // Was `Colors.white` on a near-white gradient — invisible.
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: AppConstants.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr('login_subtitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
                ),
                const SizedBox(height: 28),
                if (_errorMessage != null) ...[
                  _LoginErrorBanner(message: _errorMessage!),
                  const SizedBox(height: 18),
                ],
                GlassCard(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: tr('enter_email'),
                            labelText: tr('email'),
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return tr('email_required');
                            }
                            if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,}$')
                                .hasMatch(value.trim())) {
                              return tr('invalid_email');
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _handleLogin(),
                          decoration: InputDecoration(
                            hintText: tr('enter_password'),
                            labelText: tr('password'),
                            prefixIcon: const Icon(Icons.lock_outlined),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                              onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return tr('password_required');
                            }
                            // No length rule here: sign-in only needs to match
                            // what is stored, and the old `length < 6` check
                            // rejected any legitimate shorter legacy password.
                            return null;
                          },
                        ),
                        const SizedBox(height: 26),
                        GradientButton(
                          label: tr('login_btn'),
                          loading: _isLoading,
                          onPressed: _handleLogin,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  tr('app_footer_version'),
                  style: const TextStyle(fontSize: 11, color: AppConstants.textSecondary),
                ),
                if (_registrationEnabled) ...[
                  const SizedBox(height: 22),
                  Text(
                    tr('no_account'),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppConstants.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const RegisterScreen()),
                        );
                      },
                      icon: const Icon(Icons.person_add_rounded,
                          size: 19, color: AppConstants.tealDeep),
                      label: Text(
                        tr('sign_up'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.tealDeep,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginErrorBanner extends StatelessWidget {
  final String message;

  const _LoginErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppConstants.accentRed.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppConstants.accentRed.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppConstants.accentRed, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              // Was `Colors.white` — invisible on the light background.
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppConstants.accentRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
