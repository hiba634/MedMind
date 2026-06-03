import 'package:flutter/material.dart';
import 'package:medmind/core/constants/app_constants.dart';
import 'package:medmind/core/theme/app_theme.dart';
import 'package:medmind/core/widgets/common_widgets.dart';
import 'package:medmind/services/auth_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Role Selection Screen
// ─────────────────────────────────────────────────────────────────────────────
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 48),

                          // Logo mark
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.4),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.medication_liquid_rounded,
                                color: Colors.black, size: 28),
                          ),
                          const SizedBox(height: 40),

                          // Headline
                          RichText(
                            text: TextSpan(
                              style: AppTheme.display,
                              children: [
                                const TextSpan(text: 'Welcome to\n'),
                                TextSpan(
                                  text: 'MedMind',
                                  style: AppTheme.display.copyWith(
                                    foreground: Paint()
                                      ..shader = const LinearGradient(
                                        colors: [AppTheme.primary, AppTheme.secondary],
                                      ).createShader(
                                        const Rect.fromLTWH(0, 0, 200, 60)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'AI-Powered Medicine Management\nBuilt for Pakistan.',
                            style: AppTheme.body.copyWith(
                              color: AppTheme.textSecondary, height: 1.5),
                          ),

                          const Spacer(),

                          // CTA label
                          Text('Choose your portal',
                            style: AppTheme.label.copyWith(
                              color: AppTheme.textMuted,
                              letterSpacing: 1.5,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Patient card
                          _RoleCard(
                            icon: Icons.person_rounded,
                            title: 'Patient Portal',
                            subtitle: 'Find medicines · Scan barcodes · AI allergy check',
                            gradient: AppTheme.primaryGradient,
                            onTap: () => Navigator.pushNamed(
                              context, '/signup', arguments: AppConstants.roleUser),
                          ),
                          const SizedBox(height: 14),

                          // Dispenser card
                          _RoleCard(
                            icon: Icons.storefront_rounded,
                            title: 'Dispenser Portal',
                            subtitle: 'Manage inventory · Track stock · Verify medicines',
                            gradient: AppTheme.dispenserGradient,
                            onTap: () => Navigator.pushNamed(
                              context, '/signup', arguments: AppConstants.roleDispenser),
                          ),
                          const SizedBox(height: 32),

                          // Login link
                          Center(
                            child: GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/login'),
                              child: RichText(
                                text: TextSpan(
                                  style: AppTheme.bodySmall,
                                  children: [
                                    const TextSpan(text: 'Already have an account? '),
                                    TextSpan(
                                      text: 'Sign In',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: widget.gradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: widget.gradient.colors.first.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(widget.icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: AppTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(widget.subtitle, style: AppTheme.bodySmall),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                  color: AppTheme.textSecondary, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sign Up Screen
// ─────────────────────────────────────────────────────────────────────────────
class SignUpScreen extends StatefulWidget {
  final String role;
  const SignUpScreen({super.key, required this.role});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  bool get _isDispenser => widget.role == AppConstants.roleDispenser;

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService().signUp(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        role: widget.role,
      );
      if (!mounted) return;
      if (_isDispenser) {
        Navigator.pushReplacementNamed(context, '/dispenser/setup');
      } else {
        Navigator.pushReplacementNamed(context, '/user/profile-setup');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()),
          backgroundColor: AppTheme.danger));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _isDispenser
        ? AppTheme.dispenserGradient
        : AppTheme.primaryGradient;
    final accentColor = _isDispenser ? AppTheme.purple : AppTheme.primary;

    return LoadingOverlay(
      isLoading: _loading,
      message: 'Creating your account...',
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                          color: AppTheme.textPrimary, size: 20),
                      ),
                    ),
                    const SizedBox(height: 32),

                    GradientHeaderCard(
                      title: _isDispenser
                          ? 'Dispenser Sign Up'
                          : 'Patient Sign Up',
                      subtitle: _isDispenser
                          ? 'Create your pharmacy account'
                          : 'Start managing your medications',
                      gradient: gradient,
                      icon: _isDispenser
                          ? Icons.storefront_rounded
                          : Icons.person_rounded,
                    ),
                    const SizedBox(height: 32),

                    AppTextField(
                      label: 'FULL NAME',
                      hint: 'Your name',
                      controller: _nameCtrl,
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'EMAIL ADDRESS',
                      hint: 'you@example.com',
                      controller: _emailCtrl,
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) =>
                          v == null || !v.contains('@') ? 'Enter a valid email' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'PASSWORD',
                      hint: 'Min. 8 characters',
                      controller: _passwordCtrl,
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: _obscure,
                      suffix: GestureDetector(
                        onTap: () => setState(() => _obscure = !_obscure),
                        child: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppTheme.textMuted,
                          size: 20,
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.length < 8 ? 'Min. 8 characters' : null,
                    ),
                    const SizedBox(height: 32),

                    GradientButton(
                      label: 'Create Account',
                      onTap: _signUp,
                      isLoading: _loading,
                      icon: Icons.arrow_forward_rounded,
                      colors: gradient.colors,
                      textColor: Colors.white,
                    ),
                    const SizedBox(height: 20),

                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.pushReplacementNamed(
                            context, '/login'),
                        child: RichText(
                          text: TextSpan(
                            style: AppTheme.bodySmall,
                            children: [
                              const TextSpan(text: 'Already have an account? '),
                              TextSpan(
                                text: 'Sign In',
                                style: AppTheme.bodySmall.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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

// ─────────────────────────────────────────────────────────────────────────────
// Login Screen
// ─────────────────────────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final user = await AuthService().signIn(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      if (user.role == AppConstants.roleDispenser) {
        Navigator.pushReplacementNamed(context, '/dispenser/home');
      } else {
        Navigator.pushReplacementNamed(context, '/user/home');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()),
          backgroundColor: AppTheme.danger));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _loading,
      message: 'Signing in...',
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                          color: AppTheme.textPrimary, size: 20),
                      ),
                    ),
                    const SizedBox(height: 40),

                    Text('Welcome\nback', style: AppTheme.display),
                    const SizedBox(height: 8),
                    Text('Sign in to your MedMind account',
                      style: AppTheme.body.copyWith(
                        color: AppTheme.textSecondary)),
                    const SizedBox(height: 40),

                    AppTextField(
                      label: 'EMAIL ADDRESS',
                      hint: 'you@example.com',
                      controller: _emailCtrl,
                      prefixIcon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) =>
                          v == null || !v.contains('@') ? 'Enter a valid email' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'PASSWORD',
                      hint: '••••••••',
                      controller: _passwordCtrl,
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: _obscure,
                      suffix: GestureDetector(
                        onTap: () => setState(() => _obscure = !_obscure),
                        child: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppTheme.textMuted,
                          size: 20,
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Password is required' : null,
                    ),
                    const SizedBox(height: 32),

                    GradientButton(
                      label: 'Sign In',
                      onTap: _login,
                      isLoading: _loading,
                      icon: Icons.login_rounded,
                    ),
                    const SizedBox(height: 20),

                    Center(
                      child: GestureDetector(
                        onTap: () =>
                            Navigator.pushReplacementNamed(context, '/'),
                        child: RichText(
                          text: TextSpan(
                            style: AppTheme.bodySmall,
                            children: [
                              const TextSpan(text: "Don't have an account? "),
                              TextSpan(
                                text: 'Sign Up',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
