import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/colors.dart';
import '../../../core/errors/failure.dart';
import '../../../presentation/providers/app_providers.dart';
import '../../shared/widgets/error_states.dart';
class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String phone;

  const OtpVerificationScreen({super.key, required this.phone});

  factory OtpVerificationScreen.fromRoute(final GoRouterState state) {
    final uri = state.uri;
    final extra = state.extra as Map<String, dynamic>?;
    return OtpVerificationScreen(
      phone: uri.queryParameters['phone'] ?? extra?['phone'] as String? ?? '',
    );
  }

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  bool _isLoading = false;
  int _resendTimer = 60;
  bool _canResend = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _canResend = false;
    _resendTimer = 60;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() => _resendTimer--);
        return _resendTimer > 0;
      }
      return false;
    }).then((final _) {
      if (mounted) setState(() => _canResend = true);
    });
  }

  String get _formattedPhoneDisplay {
    final trimmed = widget.phone.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.startsWith('+') ? trimmed : '+91 $trimmed';
  }

  Future<void> _handleVerify() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authStateProvider.notifier).verifyOtp(widget.phone, _otpController.text.trim());
      if (mounted) {
        final user = ref.read(authStateProvider).valueOrNull;
        if (user?.role == AppConstants.roleAdmin) {
          context.go('/admin/dashboard');
        } else {
          context.go('/shopkeeper/home');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e is Failure ? e.message : e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleResend() async {
    if (!_canResend) return;

    setState(() => _isLoading = true);

    try {
      await ref.read(authStateProvider.notifier).sendOtp(widget.phone);
      _startResendTimer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent successfully'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e is Failure ? e.message : e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Center(
                      child: Text(
                        'VIQ',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                  
                  // Title
                  Text(
                    'Verify Your Phone',
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'We\'ve sent a 6-digit code to $_formattedPhoneDisplay',
                    style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  
                  // Error Message
                  if (_errorMessage != null)
                    ErrorBanner(
                      message: _errorMessage!,
                      onDismiss: () => setState(() => _errorMessage = null),
                    ),
                  
                  // OTP Input
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _otpController,
                          decoration: const InputDecoration(
                            labelText: 'Enter OTP',
                            hintText: '000000',
                            prefixIcon: Icon(Icons.lock_outline),
                            counterText: '',
                          ),
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          maxLength: 6,
                          validator: (final value) {
                            if (value == null || value.isEmpty) return 'Please enter OTP';
                            if (value.length != 6) return 'OTP must be 6 digits';
                            return null;
                          },
                          onFieldSubmitted: (final _) => _handleVerify(),
                        ),
                        const SizedBox(height: 24),
                        
                        // Verify Button
                        FilledButton(
                          onPressed: _isLoading ? null : _handleVerify,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Verify & Sign In'),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Resend OTP
                        TextButton(
                          onPressed: _canResend && !_isLoading ? _handleResend : null,
                          child: Text(
                            _canResend
                                ? 'Resend OTP'
                                : 'Resend OTP in ${_resendTimer}s',
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Change Phone Number
                        TextButton(
                          onPressed: () => context.go('/auth/login'),
                          child: const Text('Change Phone Number'),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Footer
                  Text(
                    'By verifying, you agree to our Terms of Service and Privacy Policy.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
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