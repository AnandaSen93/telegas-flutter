import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../shared/api/api_exception.dart';
import 'otp_verification_api.dart';
import '../../../shared/theme/app_design.dart';
import 'email_verified_view.dart';
import 'otp_verification_provider.dart';

class OtpVerificationView extends StatefulWidget {
  const OtpVerificationView({required this.email, this.onVerified, super.key});

  final String email;
  final Future<void> Function()? onVerified;

  @override
  State<OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<OtpVerificationView> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  bool _isVerifying = false;
  bool _isResending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  String? _validateOtp(String? code) {
    if (code == null || code.isEmpty) {
      return 'Enter the verification code';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      return 'Enter all 6 digits';
    }
    return null;
  }

  Future<void> _verify(OtpVerificationProvider provider) async {
    if (_isVerifying || !_formKey.currentState!.validate()) {
      return;
    }

    if (provider.isExpired) {
      _setError('This code has expired. Request a new code.');
      return;
    }

    setState(() {
      _isVerifying = true;
      _verificationError = null;
    });
    try {
      await context.read<OtpVerificationApi>().verifyEmail(
        email: widget.email,
        otp: _otpController.text,
      );
      await widget.onVerified?.call();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const EmailVerifiedView()),
      );
    } on ApiException catch (error) {
      if (mounted) {
        _setError(error.message);
      }
    } on FormatException {
      if (mounted) {
        _setError('The server returned an invalid response.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  void _setError(String message) {
    setState(() {
      _verificationError = message;
    });
  }

  String? _verificationError;

  Future<void> _resend(OtpVerificationProvider provider) async {
    if (_isResending) {
      return;
    }

    setState(() {
      _isResending = true;
      _verificationError = null;
    });
    try {
      await context.read<OtpVerificationApi>().resendEmailVerification(
        email: widget.email,
      );
      if (!mounted) {
        return;
      }
      provider.resendCode();
      _otpController.clear();
    } on ApiException catch (error) {
      if (mounted) {
        _setError(error.message);
      }
    } on FormatException {
      if (mounted) {
        _setError('The server returned an invalid response.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OtpVerificationProvider>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.mediumBlue, AppColors.blue],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppLayout.pageInset,
                      16,
                      AppLayout.pageInset,
                      24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppLayout.maxContentWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _BackButton(
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(height: 28),
                            const Text(
                              'Check your email',
                              style: AppTypography.pageTitle,
                            ),
                            const SizedBox(height: 6),
                            Text.rich(
                              TextSpan(
                                style: AppTypography.description,
                                children: [
                                  const TextSpan(
                                    text: 'Enter the 6-digit code sent to ',
                                  ),
                                  TextSpan(
                                    text: widget.email,
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            Form(
                              key: _formKey,
                              child: FormField<String>(
                                key: const Key('otp-code-field'),
                                initialValue: '',
                                validator: _validateOtp,
                                builder: (field) {
                                  final error =
                                      field.errorText ?? _verificationError;
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      ValueListenableBuilder<TextEditingValue>(
                                        valueListenable: _otpController,
                                        builder: (context, value, _) {
                                          return SizedBox(
                                            height: 52,
                                            child: Stack(
                                              children: [
                                                Row(
                                                  children: List.generate(6, (
                                                    index,
                                                  ) {
                                                    final hasDigit =
                                                        index <
                                                        value.text.length;
                                                    final isActive =
                                                        index ==
                                                        value.text.length;
                                                    return Expanded(
                                                      child: Container(
                                                        height: 52,
                                                        margin: EdgeInsets.only(
                                                          right: index == 5
                                                              ? 0
                                                              : 12,
                                                        ),
                                                        alignment:
                                                            Alignment.center,
                                                        decoration: BoxDecoration(
                                                          color: AppColors.navy
                                                              .withValues(
                                                                alpha: 0.25,
                                                              ),
                                                          border: Border.all(
                                                            color: error != null
                                                                ? const Color(
                                                                    0xFFFFB4AB,
                                                                  )
                                                                : isActive
                                                                ? AppColors
                                                                      .textMuted
                                                                : AppColors
                                                                      .textMuted
                                                                      .withValues(
                                                                        alpha:
                                                                            0.28,
                                                                      ),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          hasDigit
                                                              ? value
                                                                    .text[index]
                                                              : '',
                                                          style: const TextStyle(
                                                            color:
                                                                AppColors.white,
                                                            fontFamily:
                                                                AppTypography
                                                                    .headingFontFamily,
                                                            fontSize: 20,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                ),
                                                Positioned.fill(
                                                  child: TextField(
                                                    key: const Key('otp-code'),
                                                    controller: _otpController,
                                                    keyboardType:
                                                        TextInputType.number,
                                                    textInputAction:
                                                        TextInputAction.done,
                                                    inputFormatters: [
                                                      FilteringTextInputFormatter
                                                          .digitsOnly,
                                                      LengthLimitingTextInputFormatter(
                                                        6,
                                                      ),
                                                    ],
                                                    showCursor: false,
                                                    style: const TextStyle(
                                                      color: Colors.transparent,
                                                      fontSize: 1,
                                                    ),
                                                    decoration:
                                                        const InputDecoration(
                                                          counterText: '',
                                                          border:
                                                              InputBorder.none,
                                                          contentPadding:
                                                              EdgeInsets.zero,
                                                        ),
                                                    onChanged: (code) {
                                                      field.didChange(code);
                                                      if (_verificationError !=
                                                          null) {
                                                        setState(() {
                                                          _verificationError =
                                                              null;
                                                        });
                                                      }
                                                    },
                                                    onSubmitted: (_) =>
                                                        _verify(provider),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                      if (error != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                          ),
                                          child: Text(
                                            error,
                                            style: const TextStyle(
                                              color: AppColors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.schedule_outlined,
                                  color: AppColors.textMuted,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  provider.isExpired
                                      ? 'Code has expired'
                                      : 'Code expires in ${provider.formattedExpiry}',
                                  style: AppTypography.footer,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppLayout.pageInset,
                        0,
                        AppLayout.pageInset,
                        12,
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: _isVerifying
                                  ? null
                                  : () => _verify(provider),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: AppColors.white,
                                shape: const RoundedRectangleBorder(),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: _isVerifying
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text('Verify email'),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward, size: 19),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              const Text(
                                "Didn't receive it? ",
                                style: AppTypography.footer,
                              ),
                              TextButton(
                                onPressed: _isResending
                                    ? null
                                    : () => _resend(provider),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.accent,
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Resend code',
                                  style: TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 14,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.accent,
                                  ),
                                ),
                              ),
                            ],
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
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: 38,
        height: 38,
        child: Material(
          color: AppColors.navy.withValues(alpha: 0.5),
          child: IconButton(
            padding: EdgeInsets.zero,
            tooltip: 'Back',
            onPressed: onPressed,
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.white,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}
