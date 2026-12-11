import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants.dart';
import '../core/language_service.dart';
import '../services/auth_service.dart';
import '../widgets/brand_mark.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import 'home_screen.dart';

/// Two-step signup that mirrors the web's email-verified registration.
///
/// The old screen posted to `/api/register`, which created the account with
/// `status = 'pending'` — a status `/api/login` refuses outright — so anyone who
/// signed up here could never sign in without an admin editing the database by
/// hand. The web never worked that way: it emails a verification step and then
/// creates the account as `active`. This screen now does the same, using a
/// 6-digit code instead of a link (a link would open the browser and create the
/// account on the web with a random password, losing what the user typed here).
enum _Step { form, code }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _codeController = TextEditingController();

  _Step _step = _Step.form;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  String _pendingEmail = '';

  /// Seconds left before the resend link becomes tappable again.
  int _resendCooldown = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _countryController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendCooldown = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _resendCooldown--;
        if (_resendCooldown <= 0) timer.cancel();
      });
    });
  }

  /// Step 1 — validate locally, then ask the server to email a code.
  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await AuthService().register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      country: _countryController.text.trim().isEmpty ? null : _countryController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _pendingEmail = (result['email'] as String?) ?? _emailController.text.trim();
        _step = _Step.code;
        _codeController.clear();
      } else {
        _errorMessage = (result['message'] as String?) ?? tr('registration_failed');
      }
    });

    if (result['success'] == true) _startResendCooldown();
  }

  /// Step 2 — exchange the code for an account. Success signs the student in.
  Future<void> _handleVerify() async {
    final code = _codeController.text.trim();

    if (code.length != 6) {
      setState(() => _errorMessage = tr('code_length_error'));
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await AuthService().verifyRegistration(
      email: _pendingEmail,
      code: code,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] != true) {
        _errorMessage = (result['message'] as String?) ?? tr('verification_failed');
      }
    });

    if (result['success'] == true) {
      // verifyRegistration already stored the token, so go straight in.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _handleResend() async {
    if (_resendCooldown > 0 || _isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await AuthService().resendRegistrationCode(_pendingEmail);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _startResendCooldown();
      } else {
        _errorMessage = (result['message'] as String?) ?? tr('verification_failed');
      }
    });

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('resend_code_sent'))),
      );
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: _step == _Step.form ? _buildForm() : _buildCodeStep(),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────
  //  Step 1 — details
  // ─────────────────────────────────────────────────────────

  Widget _buildForm() {
    return Column(
      children: [
        const BrandMark(),
        const SizedBox(height: 16),
        Text(
          tr('create_account'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: AppConstants.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tr('register_subtitle'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
        ),
        const SizedBox(height: 28),
        if (_errorMessage != null) ...[
          _ErrorBanner(message: _errorMessage!),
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
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: tr('enter_name'),
                    labelText: tr('full_name'),
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return tr('name_required');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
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
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: tr('enter_password'),
                    labelText: tr('password'),
                    helperText: tr('password_min_8'),
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return tr('password_required');
                    }
                    // The server enforces `min:8`; the old screen said 8 while
                    // the login screen said 6, so the two disagreed.
                    if (value.length < 8) {
                      return tr('password_min_8');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: tr('enter_confirm_password'),
                    labelText: tr('confirm_password'),
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(
                          () => _obscureConfirmPassword = !_obscureConfirmPassword),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return tr('password_required');
                    }
                    if (value != _passwordController.text) {
                      return tr('passwords_not_match');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: tr('phone_number'),
                    labelText: '${tr('phone_number')} (${tr('optional')})',
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _countryController,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _handleRegister(),
                  decoration: InputDecoration(
                    hintText: tr('country'),
                    labelText: '${tr('country')} (${tr('optional')})',
                    prefixIcon: const Icon(Icons.public_outlined),
                  ),
                ),
                const SizedBox(height: 26),
                GradientButton(
                  label: tr('register_btn'),
                  loading: _isLoading,
                  onPressed: _handleRegister,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              tr('already_have_account'),
              style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('login_btn')),
            ),
          ],
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────
  //  Step 2 — verification code
  // ─────────────────────────────────────────────────────────

  Widget _buildCodeStep() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: _isLoading
                ? null
                : () => setState(() {
                      _step = _Step.form;
                      _errorMessage = null;
                    }),
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            tooltip: tr('use_different_email'),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppConstants.primaryTeal.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.mark_email_read_outlined,
              size: 44, color: AppConstants.tealDeep),
        ),
        const SizedBox(height: 20),
        Text(
          tr('check_your_email'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
            color: AppConstants.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr('code_sent_to', args: {'email': _pendingEmail}),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppConstants.textSecondary),
        ),
        const SizedBox(height: 28),
        if (_errorMessage != null) ...[
          _ErrorBanner(message: _errorMessage!),
          const SizedBox(height: 18),
        ],
        GlassCard(
          borderRadius: 24,
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                autofocus: true,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => _handleVerify(),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 10,
                  color: AppConstants.textPrimary,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••••',
                  hintStyle: TextStyle(
                    fontSize: 28,
                    letterSpacing: 10,
                    color: AppConstants.textSecondary.withValues(alpha: 0.4),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr('code_hint'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppConstants.textSecondary),
              ),
              const SizedBox(height: 22),
              GradientButton(
                label: tr('verify_btn'),
                loading: _isLoading,
                onPressed: _handleVerify,
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: (_resendCooldown > 0 || _isLoading) ? null : _handleResend,
                child: Text(
                  _resendCooldown > 0
                      ? tr('resend_code_in', args: {'seconds': '$_resendCooldown'})
                      : tr('resend_code'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: _isLoading
              ? null
              : () => setState(() {
                    _step = _Step.form;
                    _errorMessage = null;
                  }),
          icon: const Icon(Icons.edit_outlined, size: 16),
          label: Text(tr('use_different_email')),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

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
