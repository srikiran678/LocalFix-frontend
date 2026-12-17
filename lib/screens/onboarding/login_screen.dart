import 'package:flutter/material.dart';

import '../../models/localfix_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/localfix_components.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state});

  final LocalFixState state;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _syncedRemembered = false;

  late final TextEditingController _nameController;
  late final TextEditingController _identifierController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _rememberMe = widget.state.rememberMe;
    _nameController = TextEditingController();
    _identifierController = TextEditingController(
      text: widget.state.rememberedIdentifier,
    );
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
    widget.state.addListener(_syncRememberedOnce);
  }

  @override
  void dispose() {
    widget.state.removeListener(_syncRememberedOnce);
    _nameController.dispose();
    _identifierController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _syncRememberedOnce() {
    if (!mounted || _syncedRemembered) return;
    final remembered = widget.state.rememberedIdentifier;
    if (remembered.isNotEmpty && _identifierController.text.isEmpty) {
      _syncedRemembered = true;
      setState(() {
        _identifierController.text = remembered;
        _rememberMe = widget.state.rememberMe;
      });
    }
  }

  bool _looksLikeEmail(String val) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(val.trim());

  bool _looksLikePhone(String val) {
    final digits = val.replaceAll(RegExp(r'\D'), '');
    return digits.length == 10 ||
        (digits.startsWith('91') && digits.length == 12);
  }

  bool get _identifierValid {
    final val = _identifierController.text.trim();
    return _looksLikeEmail(val) || _looksLikePhone(val);
  }

  bool get _signUpValid =>
      _nameController.text.trim().length >= 2 &&
      _looksLikePhone(_phoneController.text) &&
      _looksLikeEmail(_emailController.text) &&
      _passwordController.text.length >= 6;

  bool get _signInValid =>
      _identifierValid && _passwordController.text.length >= 6;

  Future<void> _submit() async {
    if (_isSignUp) {
      await widget.state.signUpWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
        fullName: _nameController.text,
        phone: _phoneController.text,
        rememberMe: _rememberMe,
      );
    } else {
      await widget.state.signInWithMobileOrEmail(
        identifier: _identifierController.text,
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
    }
  }

  Future<void> _forgotPassword() async {
    final emailCandidate = _isSignUp
        ? _emailController.text.trim()
        : (_looksLikeEmail(_identifierController.text)
              ? _identifierController.text.trim()
              : '');
    if (emailCandidate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter your registered email address above to receive a password reset link.',
          ),
        ),
      );
      return;
    }
    await widget.state.sendPasswordRecovery(emailCandidate);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            LocalFixHeader(
              title: '',
              onBack: () {
                state.clearAuthMessages();
                state.go(AppScreen.role);
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tealSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        state.isTech
                            ? 'TECHNICIAN PORTAL'
                            : 'LOCALFIX ACCOUNT',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.3,
                          color: AppColors.tealPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isSignUp ? 'Create your account' : 'Welcome back',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: AppColors.slate900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isSignUp
                          ? 'Register as ${state.isTech ? "a verified Technician" : "a Customer"} with your mobile number, email & password.'
                          : 'Sign in with your mobile number or email and password.',
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: AppColors.slate500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.slate100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModeTabButton(
                              label: 'Sign in',
                              active: !_isSignUp,
                              onTap: () {
                                state.clearAuthMessages();
                                setState(() => _isSignUp = false);
                              },
                            ),
                          ),
                          Expanded(
                            child: _ModeTabButton(
                              label: 'Create account',
                              active: _isSignUp,
                              onTap: () {
                                state.clearAuthMessages();
                                setState(() => _isSignUp = true);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.authError != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.red50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          state.authError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.red700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    if (state.authInfo != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.tealSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          state.authInfo!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.tealDark,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!_isSignUp) ...[
                            _buildField(
                              label: 'Mobile number or email',
                              controller: _identifierController,
                              hint: '9876543210 or name@example.com',
                              keyboardType: TextInputType.emailAddress,
                              icon: _looksLikePhone(_identifierController.text)
                                  ? Icons.phone_android_rounded
                                  : Icons.person_outline_rounded,
                            ),
                            if (_identifierController.text.isNotEmpty &&
                                !_identifierValid) ...[
                              const SizedBox(height: 6),
                              const Text(
                                'Enter a 10-digit mobile number or a valid email address.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.red600,
                                ),
                              ),
                            ],
                          ] else ...[
                            _buildField(
                              label: 'Full name',
                              controller: _nameController,
                              hint: 'Ananya Reddy',
                              icon: Icons.person_outline_rounded,
                            ),
                            const SizedBox(height: 14),
                            _buildPhoneField(),
                            const SizedBox(height: 14),
                            _buildField(
                              label: 'Email address',
                              controller: _emailController,
                              hint: 'name@example.com',
                              keyboardType: TextInputType.emailAddress,
                              icon: Icons.mail_outline_rounded,
                            ),
                          ],
                          const SizedBox(height: 14),
                          const Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(color: AppColors.slate200),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 19,
                                  color: AppColors.slate400,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    onChanged: (_) => setState(() {}),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: 'Minimum 6 characters',
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () =>
                                        _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 19,
                                    color: AppColors.slate400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () {
                                    final next = !_rememberMe;
                                    setState(() => _rememberMe = next);
                                    state.setRememberMe(next);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: Checkbox(
                                            value: _rememberMe,
                                            activeColor: AppColors.tealPrimary,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            onChanged: (v) {
                                              final next = v ?? true;
                                              setState(
                                                () => _rememberMe = next,
                                              );
                                              state.setRememberMe(next);
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Remember me',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.slate700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!_isSignUp)
                                  TextButton(
                                    onPressed: _forgotPassword,
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 32),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Forgot password?',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.tealPrimary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          LocalFixButton(
                            label: state.authBusy
                                ? 'Please wait…'
                                : _isSignUp
                                    ? 'Create account'
                                    : 'Sign in',
                            disabled: state.authBusy ||
                                (_isSignUp ? !_signUpValid : !_signInValid),
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                    if (!state.isTech) ...[
                      const SizedBox(height: 20),
                      const Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'or explore directory',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.slate400,
                              ),
                            ),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LocalFixButton(
                        label: 'Browse technicians without signing in',
                        variant: LocalFixButtonVariant.outline,
                        onPressed: () => state.go(AppScreen.location),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            "By continuing, you agree to LocalFix's ",
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: AppColors.slate400,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showLegalSheet(
                              context,
                              title: 'Terms of Service',
                              body:
                                  'LocalFix connects customers with independent local service technicians. '
                                  'Booking requests reflect estimated visit fees only; final repair costs are agreed on-site before work begins. '
                                  'Both parties agree to maintain accurate profile details and respectful conduct.',
                            ),
                            child: const Text(
                              'Terms of Service',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.slate500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          const Text(
                            ' and ',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: AppColors.slate400,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showLegalSheet(
                              context,
                              title: 'Privacy Policy',
                              body:
                                  'LocalFix collects only the account, address, and booking details needed to fulfill service requests. '
                                  'Your contact details and address are shared with a technician only when you submit a booking request. '
                                  'You can review or manage your privacy controls from Profile → Privacy & security.',
                            ),
                            child: const Text(
                              'Privacy Policy',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.slate500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          const Text(
                            '.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: AppColors.slate400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mobile number',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '+91',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate700,
                  ),
                ),
              ),
              Container(width: 1, height: 22, color: AppColors.slate200),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '98765 43210',
                      isDense: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: AppColors.slate400),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: hint,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLegalSheet(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: const TextStyle(
                fontSize: 13,
                height: 1.55,
                color: AppColors.slate600,
              ),
            ),
            const SizedBox(height: 18),
            LocalFixButton(
              label: 'Close',
              onPressed: () => Navigator.pop(sheetCtx),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? AppColors.slate900 : AppColors.slate500,
          ),
        ),
      ),
    );
  }
}
