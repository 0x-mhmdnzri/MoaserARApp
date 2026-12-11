import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../data/settings_store.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../widgets/common.dart';

enum _Phase { input, verifying, error, locked, done }

/// Step 2 of demo sign-in: six code boxes over one hidden field. The code is
/// checked automatically after the sixth digit; three wrong codes lock the
/// form until a new code is requested. Success shows a welcome step whose
/// button continues to onboarding or the map.
class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.phone});
  final String phone;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  static const _resendAfter = 90;
  static const _maxTries = 3;
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  Timer? _work;
  int _sec = _resendAfter;
  int _left = _maxTries;
  int _errs = 0;
  int _sent = 1; // replays the "code sent" banner
  _Phase _phase = _Phase.input;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _sec = _resendAfter;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _sec = math.max(0, _sec - 1));
      if (_sec == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _work?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/login');

  void _changed(String v) {
    if (_phase == _Phase.locked || _phase == _Phase.verifying) return;
    setState(() => _phase = _phase == _Phase.error && v.isEmpty ? _Phase.error : _Phase.input);
    if (v.length == 6) _submit(v);
  }

  void _submit(String c) {
    setState(() => _phase = _Phase.verifying);
    _work?.cancel();
    // Feels like a network check; the demo verifies locally.
    _work = Timer(const Duration(milliseconds: 900), () {
      if (ref.read(authProvider.notifier).verify(widget.phone, c)) {
        _timer?.cancel();
        _focus.unfocus();
        setState(() => _phase = _Phase.done);
        return;
      }
      _code.clear();
      setState(() {
        _left--;
        _errs++;
        _phase = _left <= 0 ? _Phase.locked : _Phase.error;
      });
    });
  }

  void _resend() {
    _work?.cancel();
    _code.clear();
    setState(() {
      _startTimer();
      _left = _maxTries;
      _phase = _Phase.input;
      _sent++;
    });
  }

  /// Demo stand-in for Android's SMS autofill: types the code digit by digit.
  void _autofill() {
    _work?.cancel();
    _code.clear();
    setState(() => _phase = _Phase.input);
    var i = 0;
    _work = Timer.periodic(const Duration(milliseconds: 110), (t) {
      i++;
      _code.text = demoOtp.substring(0, i);
      setState(() {});
      if (i == demoOtp.length) {
        t.cancel();
        _submit(demoOtp);
      }
    });
  }

  void _enter() => context.go(ref.read(settingsProvider).onboarded ? '/map' : '/onboarding');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final done = _phase == _Phase.done;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Transform.translate(
                      offset: Offset(Directionality.of(context) == TextDirection.rtl ? 12 : -12, 0),
                      child: RoundIconButton(
                        icon: Icons.arrow_back,
                        label: l.otpBack,
                        onPressed: _back,
                        background: Colors.transparent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: AnimatedSwitcher(
                        duration: Motion.of(context, 300),
                        child: done ? _Welcome(key: const ValueKey('done'), l: l) : _form(l),
                      ),
                    ),
                  ),
                  if (done)
                    Entrance(
                      delay: 480,
                      child: PrimaryButton(label: l.ob2Enter, onPressed: _enter),
                    )
                  else if (_phase != _Phase.verifying) ...[
                    DashedBorder(
                      child: Pressable(
                        onTap: _autofill,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Center(
                            child: Text(l.otpAutofill, style: const TextStyle(fontSize: 14, color: AppColors.text2)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.otpDemoHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, height: 1.8, color: AppColors.muted),
                    ),
                  ],
                ],
              ),
            ),
            if (!done) _SentBanner(key: ValueKey(_sent), text: l.otpSent),
          ],
        ),
      ),
    );
  }

  Widget _form(AppLocalizations l) {
    final masked = fmtDigits(context, maskPhone(widget.phone));
    final body = l.otpBody('\u0000').split('\u0000');
    final time = fmtDigits(
      context,
      '${(_sec ~/ 60).toString().padLeft(2, '0')}:${(_sec % 60).toString().padLeft(2, '0')}',
    );
    final err = _phase == _Phase.error || _phase == _Phase.locked;
    final busy = _phase == _Phase.verifying;
    final msg = switch (_phase) {
      _Phase.verifying => l.otpChecking,
      _Phase.error => l.otpWrong(fmtNum(context, _left)),
      _Phase.locked => l.otpLocked,
      _ => l.otpAuto,
    };
    final canResend = _sec == 0 || _phase == _Phase.locked;

    return Entrance(
      key: const ValueKey('form'),
      dy: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.otpTitle, style: const TextStyle(fontSize: 26, height: 1.5, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 24),
          Shake(
            count: _errs,
            child: _CodeBoxes(
              controller: _code,
              focus: _focus,
              error: err,
              busy: busy,
              enabled: !busy && _phase != _Phase.locked,
              label: l.otpLabel,
              onChanged: _changed,
            ),
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 24),
            child: Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  if (busy) ...[const Spinner(), const SizedBox(width: 8)],
                  Expanded(
                    child: Text(
                      msg,
                      style: TextStyle(fontSize: 14, height: 1.7, color: err ? AppColors.danger : AppColors.text3),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              if (canResend)
                Entrance(
                  duration: 300,
                  child: Pressable(
                    onTap: _resend,
                    radius: 10,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.lineStrong),
                      ),
                      child: Text(l.otpResend, style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                )
              else
                Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 14, color: AppColors.text3),
                    children: [
                      TextSpan(text: '${l.otpResendIn} '),
                      TextSpan(
                        text: '\u2066$time\u2069',
                        style: const TextStyle(color: AppColors.text, fontFeatures: [FontFeature.tabularFigures()]),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              if (_phase == _Phase.error)
                Text(
                  l.otpTriesLeft(fmtNum(context, _left)),
                  style: const TextStyle(fontSize: 14, color: AppColors.disabled),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Success: a turquoise disc pops in, the tick draws itself, text rises.
class _Welcome extends StatefulWidget {
  const _Welcome({super.key, required this.l});
  final AppLocalizations l;

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> with SingleTickerProviderStateMixin {
  late final _tick = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _tick.value = 1;
    } else if (!_tick.isAnimating && !_tick.isCompleted) {
      Future<void>.delayed(const Duration(milliseconds: 220), () => mounted ? _tick.forward() : null);
    }
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 64),
        child: Column(
          children: [
            Entrance(
              duration: 420,
              dy: 0,
              scale: 0.7,
              curve: Motion.pop,
              child: AnimatedBuilder(
                animation: _tick,
                builder: (context, _) =>
                    CustomPaint(size: const Size.square(96), painter: _TickPainter(Motion.out.transform(_tick.value))),
              ),
            ),
            const SizedBox(height: 16),
            Entrance(
              delay: 300,
              child: Semantics(
                header: true,
                child: Text(l.otpWelcome, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 16),
            Entrance(
              delay: 380,
              child: Text(
                l.otpWelcomeBody,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, height: 1.9, color: AppColors.text2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 96);
    canvas.drawCircle(const Offset(48, 48), 44, Paint()..color = AppColors.here);
    final path = Path()
      ..moveTo(30, 49)
      ..lineTo(42, 61)
      ..lineTo(66, 35);
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * t),
      Paint()
        ..color = AppColors.ground
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.t != t;
}

/// "Code sent" banner: drops in from the top, holds, lifts away (2.8 s).
class _SentBanner extends StatefulWidget {
  const _SentBanner({super.key, required this.text});
  final String text;

  @override
  State<_SentBanner> createState() => _SentBannerState();
}

class _SentBannerState extends State<_SentBanner> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..forward();
  static final _opacity = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Motion.out)), weight: 12),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 73),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 15),
  ]);
  static final _dy = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: -24.0, end: 0.0).chain(CurveTween(curve: Motion.out)), weight: 12),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 73),
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -12.0), weight: 15),
  ]);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 16,
      right: 16,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          if (_c.isCompleted) return const SizedBox.shrink();
          final reduced = Motion.reduced(context);
          return IgnorePointer(
            child: Opacity(
              opacity: reduced ? 1 : _opacity.transform(_c.value),
              child: Transform.translate(offset: Offset(0, reduced ? 0 : _dy.transform(_c.value)), child: child),
            ),
          );
        },
        child: Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: AppColors.text, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                const Icon(Icons.mail_outline, size: 20, color: AppColors.ground),
                const SizedBox(width: 10),
                Text(
                  widget.text,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.ground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Six 60dp boxes (LTR) drawn over a transparent [TextField] that owns input,
/// autofill (one-time-code) and accessibility. Each digit pops in.
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({
    required this.controller,
    required this.focus,
    required this.error,
    required this.busy,
    required this.enabled,
    required this.label,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool error;
  final bool busy;
  final bool enabled;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final code = controller.text;
    final d = Motion.of(context, 160);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: AnimatedOpacity(
              duration: Motion.of(context, 200),
              opacity: busy ? 0.5 : 1,
              child: Row(
                children: [
                  for (var i = 0; i < 6; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedContainer(
                        duration: d,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            width: 2,
                            color: error
                                ? AppColors.danger
                                : i == code.length && !busy
                                ? AppColors.text
                                : i < code.length
                                ? AppColors.handle
                                : AppColors.line,
                          ),
                        ),
                        child: i < code.length
                            ? Entrance(
                                key: ValueKey('$i${code[i]}'),
                                duration: 180,
                                dy: 0,
                                scale: 0.7,
                                curve: Motion.pop,
                                child: Text(
                                  fmtDigits(context, code[i]),
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                key: const Key('otp'),
                controller: controller,
                focusNode: focus,
                enabled: enabled,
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
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
