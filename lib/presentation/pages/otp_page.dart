import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/settings_store.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

/// Step 2 of demo sign-in: six code boxes over one hidden field.
/// On success the router redirects (auth change) to onboarding or the map.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.phone});
  final String phone;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  static const _resendAfter = 105; // design: 01:45
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _left = _resendAfter;
  String? _error;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _left = _resendAfter;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/login');

  void _verify() {
    if (!ref.read(authProvider.notifier).verify(widget.phone, _code.text)) {
      setState(() => _error = AppLocalizations.of(context).otpError);
    }
  }

  void _resend() {
    setState(_startTimer);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).otpResent)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final code = _code.text;
    final masked = fmtDigits(context, maskPhone(widget.phone));
    final body = l.otpBody('\u0000').split('\u0000');
    final time = fmtDigits(
      context,
      '${(_left ~/ 60).toString().padLeft(2, '0')}:${(_left % 60).toString().padLeft(2, '0')}',
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: RoundIconButton(
                  icon: Icons.arrow_back,
                  label: l.otpBack,
                  onPressed: _back,
                  background: Colors.transparent,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsetsDirectional.only(start: 12, top: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l.otpTitle,
                          style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.text2),
                          children: [
                            TextSpan(text: body.first),
                            TextSpan(
                              text: '\u2066$masked\u2069',
                              style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: '${body.last} '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: Pressable(
                                onTap: _back,
                                radius: 4,
                                child: Text(
                                  l.otpEdit,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.text,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.text,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      _CodeBoxes(
                        controller: _code,
                        focus: _focus,
                        error: _error != null,
                        label: l.otpLabel,
                        onChanged: () {
                          if (_error != null) setState(() => _error = null);
                        },
                        onDone: _verify,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(_error!, style: const TextStyle(fontSize: 13, color: AppColors.danger)),
                        ),
                      ],
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              _left > 0 ? l.otpResendIn(time) : '',
                              style: const TextStyle(fontSize: 14, color: AppColors.text3),
                            ),
                          ),
                          Pressable(
                            onTap: _left > 0 ? null : _resend,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44, minWidth: 48),
                              child: Center(
                                child: Text(
                                  l.otpResend,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _left > 0 ? AppColors.disabled : AppColors.text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton(label: l.otpVerify, onPressed: code.length == 6 ? _verify : null),
                    const SizedBox(height: 12),
                    Text(
                      l.otpDemoHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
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

/// Six 60dp boxes (LTR) drawn over a transparent [TextField] that owns input,
/// autofill (one-time-code) and accessibility.
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({
    required this.controller,
    required this.focus,
    required this.error,
    required this.label,
    required this.onChanged,
    required this.onDone,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool error;
  final String label;
  final VoidCallback onChanged;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final code = controller.text;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 6; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 60,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          width: 2,
                          color: error
                              ? AppColors.danger
                              : i == code.length
                              ? AppColors.text
                              : i < code.length
                              ? AppColors.lineStrong
                              : AppColors.line,
                        ),
                      ),
                      child: Text(
                        i < code.length ? fmtDigits(context, code[i]) : '',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                key: const Key('otp'),
                controller: controller,
                focusNode: focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [
                  TextInputFormatter.withFunction((_, v) {
                    final d = asciiDigits(v.text).replaceAll(RegExp('[^0-9]'), '');
                    final t = d.length > 6 ? d.substring(0, 6) : d;
                    return TextEditingValue(
                      text: t,
                      selection: TextSelection.collapsed(offset: t.length),
                    );
                  }),
                ],
                decoration: InputDecoration(border: InputBorder.none, labelText: label),
                onChanged: (v) {
                  onChanged();
                  if (v.length == 6) onDone();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
