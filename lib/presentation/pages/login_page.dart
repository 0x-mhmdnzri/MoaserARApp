import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/settings_store.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/common.dart';

/// Step 1 of demo sign-in: mobile number. No SMS is sent; see [demoOtp].
/// The field keeps only the 10 national digits (9xx…), groups them as
/// `912 345 6789`, and says live what is missing.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _focus = FocusNode();
  bool _touched = false;
  int _tries = 0;

  String get _digits => _phone.text.replaceAll(' ', '');
  bool get _valid => RegExp(r'^9\d{9}$').hasMatch(_digits);

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus && _digits.isNotEmpty) _touched = true;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    if (!_valid) {
      setState(() {
        _tries++;
        _touched = true;
      });
      return;
    }
    context.push('/otp', extra: normalizePhone(_digits));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = _digits;
    final valid = _valid;
    final showErr = (_touched || _tries > 0) && !valid;
    final String msg;
    if (valid) {
      msg = l.loginValid;
    } else if (!showErr) {
      msg = l.loginPhoneExample;
    } else if (d.isEmpty) {
      msg = l.loginErrEmpty;
    } else if (d[0] != '9') {
      msg = l.loginErrStart;
    } else {
      msg = l.loginErrLength(fmtNum(context, 10 - d.length));
    }
    final msgColor = showErr ? AppColors.danger : (valid ? AppColors.here : AppColors.text3);
    final border = showErr
        ? AppColors.danger
        : valid
        ? AppColors.here
        : (_focus.hasFocus ? AppColors.text2 : AppColors.lineStrong);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Entrance(
                        dy: 14,
                        duration: 480,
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
                            const SizedBox(height: 16),
                            Semantics(
                              header: true,
                              child: Text(
                                l.loginTitle,
                                style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l.loginBody,
                              style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.text2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      Entrance(
                        delay: 90,
                        dy: 14,
                        duration: 480,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(l.loginPhone, style: const TextStyle(fontSize: 14, color: AppColors.text2)),
                            const SizedBox(height: 10),
                            Shake(
                              count: _tries,
                              amount: 7,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: AnimatedContainer(
                                  duration: Motion.of(context, 160),
                                  height: 60,
                                  padding: const EdgeInsets.only(left: 16, right: 6),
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
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.text2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextField(
                                          key: const Key('phone'),
                                          controller: _phone,
                                          focusNode: _focus,
                                          keyboardType: TextInputType.phone,
                                          autofillHints: const [AutofillHints.telephoneNumberNational],
                                          inputFormatters: [_PhoneFormatter()],
                                          textInputAction: TextInputAction.done,
                                          style: const TextStyle(fontSize: 19, letterSpacing: 1.14),
                                          decoration: InputDecoration(
                                            border: InputBorder.none,
                                            hintText: l.loginPhoneHint,
                                            hintStyle: const TextStyle(color: AppColors.disabled),
                                          ),
                                          onChanged: (_) => setState(() {}),
                                          onSubmitted: (_) => _send(),
                                        ),
                                      ),
                                      if (valid)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 10),
                                          child: Entrance(
                                            duration: 260,
                                            dy: 0,
                                            scale: 0.6,
                                            curve: Motion.pop,
                                            child: _Check(),
                                          ),
                                        )
                                      else if (d.isNotEmpty)
                                        Pressable(
                                          onTap: () => setState(() {
                                            _phone.clear();
                                            _touched = false;
                                          }),
                                          label: l.loginClear,
                                          radius: 22,
                                          child: const SizedBox(
                                            width: 44,
                                            height: 44,
                                            child: Icon(Icons.close, size: 20, color: AppColors.text3),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Semantics(
                                    liveRegion: showErr,
                                    child: AnimatedDefaultTextStyle(
                                      duration: Motion.of(context, 160),
                                      style: TextStyle(
                                        fontFamily: 'Vazirmatn',
                                        fontSize: 13,
                                        height: 1.7,
                                        color: msgColor,
                                      ),
                                      child: Text(msg),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ExcludeSemantics(
                                  child: Text(
                                    l.loginCount(fmtNum(context, d.length), fmtNum(context, 10)),
                                    style: const TextStyle(fontSize: 13, height: 1.7, color: AppColors.disabled),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Entrance(
                delay: 180,
                dy: 14,
                duration: 480,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton(label: l.loginSend, onPressed: _send, enabled: valid),
                    const SizedBox(height: 16),
                    Text(
                      l.loginTerms,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, height: 1.9, color: AppColors.text3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check();

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.here),
    child: const Icon(Icons.check, size: 18, color: AppColors.ground, weight: 700),
  );
}

/// Keeps the national number only: Persian/Arabic digits → ASCII, drops a
/// `0098`/`98`/`0` prefix, max 10 digits, shown as `912 345 6789`.
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var v = asciiDigits(newValue.text).replaceAll(RegExp(r'\D'), '');
    if (v.startsWith('0098')) {
      v = v.substring(4);
    } else if (v.length > 10 && v.startsWith('98')) {
      v = v.substring(2);
    }
    if (v.startsWith('0')) v = v.substring(1);
    if (v.length > 10) v = v.substring(0, 10);
    final parts = [
      if (v.isNotEmpty) v.substring(0, v.length.clamp(0, 3)),
      if (v.length > 3) v.substring(3, v.length.clamp(3, 6)),
      if (v.length > 6) v.substring(6),
    ];
    final text = parts.join(' ');
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
