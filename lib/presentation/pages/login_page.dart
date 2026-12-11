import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/settings_store.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/common.dart';

/// Step 1 of demo sign-in: mobile number. No SMS is sent; see [demoOtp].
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _focus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phone.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    final p = normalizePhone(_phone.text);
    if (!isValidPhone(p)) {
      setState(() => _error = AppLocalizations.of(context).loginPhoneError);
      return;
    }
    setState(() => _error = null);
    context.push('/otp', extra: p);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final border = _error != null ? AppColors.danger : (_focus.hasFocus ? AppColors.text : AppColors.line);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: const Icon(Icons.smartphone, size: 28, color: AppColors.text),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Semantics(
                        header: true,
                        child: Text(
                          l.loginTitle,
                          style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(l.loginBody, style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.text2)),
                      const SizedBox(height: 32),
                      Text(l.loginPhone, style: const TextStyle(fontSize: 14, color: AppColors.text2)),
                      const SizedBox(height: 10),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Container(
                          height: 60,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(width: 2, color: border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.only(right: 12),
                                decoration: const BoxDecoration(
                                  border: Border(right: BorderSide(color: AppColors.lineStrong)),
                                ),
                                child: const Text(
                                  '+98',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: AppColors.text2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  key: const Key('phone'),
                                  controller: _phone,
                                  focusNode: _focus,
                                  keyboardType: TextInputType.phone,
                                  autofillHints: const [AutofillHints.telephoneNumber],
                                  inputFormatters: [LengthLimitingTextInputFormatter(16)],
                                  textInputAction: TextInputAction.done,
                                  style: const TextStyle(fontSize: 19, letterSpacing: 1.1),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: l.loginPhoneHint,
                                    hintStyle: const TextStyle(color: AppColors.muted),
                                  ),
                                  onChanged: (_) {
                                    if (_error != null) setState(() => _error = null);
                                  },
                                  onSubmitted: (_) => _send(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Semantics(
                        liveRegion: _error != null,
                        child: Text(
                          _error ?? l.loginPhoneExample,
                          style: TextStyle(fontSize: 13, color: _error != null ? AppColors.danger : AppColors.text3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: l.loginSend, onPressed: _send),
              const SizedBox(height: 16),
              Text(
                l.loginTerms,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, height: 1.9, color: AppColors.text3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
