import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/errors/failure.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../presentation/providers/app_providers.dart';
import '../../shared/widgets/error_states.dart';
import '../../shared/widgets/vyapar_components.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;
  bool _usePhoneLogin = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final wasMounted = mounted;

    try {
      if (_usePhoneLogin) {
        final phone = _phoneController.text.trim();
        await ref.read(authStateProvider.notifier).sendOtp(phone);
        if (mounted) {
          context.go('/auth/verify-otp', extra: {'phone': phone});
        }
      } else {
        final email = _emailController.text.trim();
        final password = _passwordController.text;
        await ref.read(authStateProvider.notifier).signIn(email, password);

        if (mounted) {
          final user = ref.read(authStateProvider).value;
          if (user?.role == 'admin') {
            context.go('/admin/dashboard');
          } else {
            context.go('/shopkeeper/home');
          }
        }
      }
    } catch (e) {
      if (wasMounted && mounted) {
        setState(() {
          _errorMessage = e is Failure ? e.message : e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (wasMounted && mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Brand Identity
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF23344D)),
                        ),
                        child: const Center(
                          child: Text(
                            'VIQ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryTealLight,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VyaparIQ',
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'INTELLIGENCE FOR EVERY BUSINESS',
                            style: AppTextStyles.kicker.copyWith(
                              fontSize: 9.5,
                              color: isDark ? AppColors.primaryTealLight : AppColors.primaryTealDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  VyaparSurface(
                    elevated: true,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Welcome Back',
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sign in to view your verified business intelligence',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        if (_errorMessage != null) ...[
                          ErrorBanner(
                            message: _errorMessage!,
                            onDismiss: () => setState(() => _errorMessage = null),
                          ),
                          const SizedBox(height: 16),
                        ],

                        Center(
                          child: VyaparSegmentedControl<bool>(
                            items: const [false, true],
                            selected: _usePhoneLogin,
                            labelBuilder: (final phone) => phone ? 'Phone' : 'Email',
                            onChanged: (final val) => setState(() => _usePhoneLogin = val),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (!_usePhoneLogin) ...[
                                TextFormField(
                                  controller: _emailController,
                                  decoration: const InputDecoration(
                                    labelText: 'Email Address',
                                    hintText: 'you@example.com',
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: Validators.email,
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _passwordController,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    hintText: 'Enter your password',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                    ),
                                  ),
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  validator: (final value) => Validators.required(value, fieldName: 'Password'),
                                  onFieldSubmitted: (final _) => _handleLogin(),
                                ),
                              ] else ...[
                                TextFormField(
                                  controller: _phoneController,
                                  decoration: const InputDecoration(
                                    labelText: 'Phone Number',
                                    hintText: '9876543210',
                                    prefixIcon: Icon(Icons.phone_outlined),
                                    prefixText: '+91 ',
                                  ),
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.done,
                                  validator: Validators.phone,
                                  onFieldSubmitted: (final _) => _handleLogin(),
                                ),
                              ],
                              const SizedBox(height: 10),
                              if (!_usePhoneLogin)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () => context.push('/auth/forgot-password'),
                                    child: const Text('Forgot Password?'),
                                  ),
                                ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: _isLoading ? null : _handleLogin,
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Text(_usePhoneLogin ? 'Send OTP' : 'Sign In'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spacingLg),
                  Text(
                    'Private multi-tenant analytics • Secure role-based access',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
