import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/settings_store.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';

/// Demo sign-in: phone number, then OTP. Only [demoOtp] is accepted; no SMS is sent.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  String? _sentTo;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _send() {
    final p = normalizePhone(_phone.text);
    setState(() {
      if (isValidPhone(p)) {
        _sentTo = p;
        _error = null;
      } else {
        _error = AppLocalizations.of(context).loginPhoneError;
      }
    });
  }

  void _verify() {
    final ok = ref.read(authProvider.notifier).verify(_sentTo!, _otp.text);
    if (ok) {
      context.go('/tour');
    } else {
      setState(() => _error = AppLocalizations.of(context).otpError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final otpStep = _sentTo != null;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 32),
          children: [
            const Icon(Icons.phone_iphone, size: 48, color: AppColors.accent),
            const SizedBox(height: 24),
            Text(otpStep ? l.otpTitle : l.loginTitle,
                style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              otpStep ? l.otpBody(_sentTo!) : l.loginBody,
              style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.text2),
            ),
            const SizedBox(height: 28),
            if (!otpStep)
              TextField(
                key: const Key('phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.telephoneNumber],
                inputFormatters: [LengthLimitingTextInputFormatter(16)],
                decoration: InputDecoration(labelText: l.loginPhone, hintText: l.loginPhoneHint, errorText: _error),
                onSubmitted: (_) => _send(),
              )
            else ...[
              TextField(
                key: const Key('otp'),
                controller: _otp,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [LengthLimitingTextInputFormatter(6)],
                style: const TextStyle(fontSize: 22, letterSpacing: 8),
                decoration: InputDecoration(labelText: l.otpLabel, errorText: _error),
                onSubmitted: (_) => _verify(),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warn.withValues(alpha: 0.1),
                  border: Border.all(color: AppColors.warn.withValues(alpha: 0.35)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(l.otpDemoHint, style: const TextStyle(fontSize: 13, color: AppColors.warnText)),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: otpStep ? _verify : _send, child: Text(otpStep ? l.otpVerify : l.loginSend)),
            if (otpStep)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => setState(() {
                  _sentTo = null;
                  _otp.clear();
                  _error = null;
                }),
                child: Text(l.otpChangePhone),
              ),
          ],
        ),
      ),
    );
  }
}
