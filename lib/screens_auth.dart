import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'main.dart';
import 'state.dart';
import 'widgets.dart';

Widget _field(
  TextEditingController c,
  String label,
  IconData icon, {
  bool obscure = false,
  TextInputType? keyboard,
  String? error,
  Widget? suffix,
  void Function(String)? onChanged,
  bool autofill = true,
}) =>
    TextField(
      controller: c,
      obscureText: obscure,
      keyboardType: keyboard,
      onChanged: onChanged,
      autofillHints: autofill ? null : const [],
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        errorText: error,
        suffixIcon: suffix,
      ),
    );

/// Shows the one-time recovery code. It is never stored in readable form, so
/// this is the only moment it can be seen.
Future<void> showRecoveryCode(BuildContext context, AppState a, String code) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (c) => Padding(
      padding: EdgeInsets.fromLTRB(24, 26, 24, 26 + MediaQuery.of(c).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: kRed.withOpacity(0.12), shape: BoxShape.circle),
          child: const Icon(Icons.key_rounded, color: kRed, size: 26),
        ),
        const SizedBox(height: 14),
        Text(a.t('recovery_title'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(a.t('recovery_note'),
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, height: 1.5)),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: kRed.withOpacity(0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kRed.withOpacity(0.4)),
          ),
          child: Text(
            code,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2, color: kRed),
          ),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: Pop(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (c.mounted) toast(c, a.t('recovery_copy'));
              },
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: kRed, width: 1.5)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.copy_rounded, color: kRed, size: 19),
                  const SizedBox(width: 8),
                  Text(a.t('recovery_copy'),
                      style: const TextStyle(color: kRed, fontWeight: FontWeight.w800)),
                ]),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        RedButton(a.t('recovery_saved'), () {
          a.clearPendingRecovery();
          Navigator.of(c).pop();
        }, icon: Icons.check_circle_outline_rounded),
      ]),
    ),
  );
}

// ------------------------------------------------------------------ Login
class LoginPage extends StatefulWidget {
  final String? notice;
  const LoginPage({super.key, this.notice});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _show = false;
  bool _busy = false;
  String? _err;

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(26),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 12),
            const Reveal(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
              LokmaLogo(size: 84),
              SizedBox(width: 6),
              LokmaWord(size: 40)
            ])),
            const SizedBox(height: 24),
            Reveal(
                index: 1,
                child: Text(a.t('welcome'),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900))),
            Reveal(
                index: 2,
                child: Text(a.t('login_sub'),
                    style: TextStyle(fontSize: 15.5, color: Colors.grey.shade600))),
            if (widget.notice != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(widget.notice!,
                    style: const TextStyle(color: kGreen, fontWeight: FontWeight.w700)),
              ),
            const SizedBox(height: 24),
            Reveal(
              index: 3,
              child: _field(_email, a.t('email'), Icons.alternate_email_rounded,
                  keyboard: TextInputType.emailAddress, onChanged: (_) {
                if (_err != null) setState(() => _err = null);
              }),
            ),
            const SizedBox(height: 14),
            Reveal(
              index: 4,
              child: _field(_pass, a.t('password'), Icons.lock_outline_rounded,
                  obscure: !_show,
                  suffix: IconButton(
                    icon: Icon(_show ? Icons.visibility_off : Icons.visibility,
                        color: kRed),
                    onPressed: () => setState(() => _show = !_show),
                  ),
                  onChanged: (_) {
                if (_err != null) setState(() => _err = null);
              }),
            ),
            if (_err != null)
              Padding(
                padding: const EdgeInsets.only(top: 10, right: 6, left: 6),
                child: Text(_err!, style: const TextStyle(color: kRed, fontWeight: FontWeight.w700)),
              ),
            const SizedBox(height: 22),
            Reveal(
              index: 5,
              child: RedButton(_busy ? a.t('please_wait') : a.t('sign_in'), _busy ? null : _submit),
            ),
            const SizedBox(height: 6),
            Reveal(
              index: 6,
              child: Row(children: [
                Expanded(
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context)
                            .push(fadeSlide(const SignUpPage())),
                    child: Text(a.t('sign_up'),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                Container(width: 1, height: 18, color: Colors.grey.withOpacity(0.3)),
                Expanded(
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context)
                            .push(fadeSlide(const ForgotPasswordPage())),
                    child: Text(a.t('forgot'),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(a.t('secure_note'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5, height: 1.5)),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final a = Scope.of(context);
    setState(() {
      _busy = true;
      _err = null;
    });
    final err = a.signIn(_email.text, _pass.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _err = a.t(err);
      });
      return;
    }
    await a.finishSignIn();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(fadeSlide(const Shell()));
  }
}

// ---------------------------------------------------------------- Sign up
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});
  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _show = false;
  bool _busy = false;
  String? _err;

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('sign_up'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 6, 26, 30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.t('signup_sub'),
                style: TextStyle(fontSize: 15, color: Colors.grey.shade600)),
            const SizedBox(height: 20),
            Reveal(child: _field(_name, a.t('name'), Icons.person_outline_rounded)),
            const SizedBox(height: 12),
            Reveal(
                index: 1,
                child: _field(_email, a.t('email'), Icons.alternate_email_rounded,
                    keyboard: TextInputType.emailAddress)),
            const SizedBox(height: 12),
            Reveal(
                index: 2,
                child: _field(_phone, a.t('phone'), Icons.phone_outlined,
                    keyboard: TextInputType.phone)),
            const SizedBox(height: 12),
            Reveal(
                index: 3,
                child: _field(_pass, a.t('password'), Icons.lock_outline_rounded,
                    obscure: !_show,
                    suffix: IconButton(
                      icon: Icon(_show ? Icons.visibility_off : Icons.visibility,
                          color: kRed),
                      onPressed: () => setState(() => _show = !_show),
                    ))),
            const SizedBox(height: 12),
            Reveal(
                index: 4,
                child: _field(_confirm, a.t('confirm_pass'), Icons.lock_outline_rounded,
                    obscure: !_show)),
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 6, left: 6),
              child: Text(a.t('pass_rule'),
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
            ),
            if (_err != null)
              Padding(
                padding: const EdgeInsets.only(top: 10, right: 6, left: 6),
                child: Text(_err!, style: const TextStyle(color: kRed, fontWeight: FontWeight.w700)),
              ),
            const SizedBox(height: 20),
            Reveal(
              index: 5,
              child: RedButton(_busy ? a.t('please_wait') : a.t('create_account'),
                  _busy ? null : _submit),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final a = Scope.of(context);
    if (_pass.text != _confirm.text) {
      setState(() => _err = a.t('err_pass_match'));
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final err = a.signUp(
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
      password: _pass.text,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _err = a.t(err);
      });
      return;
    }
    await a.finishSignIn();
    if (!mounted) return;
    final code = a.pendingRecovery;
    Navigator.of(context).pushAndRemoveUntil(
        fadeSlide(const Shell()), (r) => r.isFirst);
    if (code != null) {
      await showRecoveryCode(context, a, code);
    }
  }
}

// -------------------------------------------------------- Forgot password
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  int _step = 0;
  bool _busy = false;
  bool _show = false;
  String? _err;

  @override
  Widget build(BuildContext context) {
    final a = Scope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(a.t('forgot'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 6, 26, 30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: kAmber.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: kAmber.withOpacity(0.5))),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded, color: Color(0xFFB77900)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(a.t('forgot_sub'),
                        style: const TextStyle(fontSize: 12.5, height: 1.5))),
              ]),
            ),
            const SizedBox(height: 20),
            if (_step == 0) ...[
              Reveal(
                child: _field(_email, a.t('email'), Icons.alternate_email_rounded,
                    keyboard: TextInputType.emailAddress),
              ),
              if (_err != null) _error(a),
              const SizedBox(height: 20),
              RedButton(a.t('next'), _busy ? null : _checkEmail),
            ] else ...[
              Reveal(
                child: _field(_code, a.t('recovery_code'), Icons.key_rounded),
              ),
              const SizedBox(height: 12),
              Reveal(
                index: 1,
                child: _field(_pass, a.t('new_pass'), Icons.lock_outline_rounded,
                    obscure: !_show,
                    suffix: IconButton(
                      icon: Icon(_show ? Icons.visibility_off : Icons.visibility,
                          color: kRed),
                      onPressed: () => setState(() => _show = !_show),
                    )),
              ),
              const SizedBox(height: 12),
              Reveal(
                index: 2,
                child: _field(_confirm, a.t('confirm_pass'), Icons.lock_outline_rounded,
                    obscure: !_show),
              ),
              if (_err != null) _error(a),
              const SizedBox(height: 20),
              RedButton(_busy ? a.t('please_wait') : a.t('reset_pass'),
                  _busy ? null : _reset),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _error(AppState a) => Padding(
        padding: const EdgeInsets.only(top: 10, right: 6, left: 6),
        child: Text(_err!, style: const TextStyle(color: kRed, fontWeight: FontWeight.w700)),
      );

  void _checkEmail() {
    final a = Scope.of(context);
    final e = _email.text.trim();
    if (!a.accountExists(e)) {
      setState(() => _err = a.t('err_no_account'));
      return;
    }
    setState(() {
      _err = null;
      _step = 1;
    });
  }

  Future<void> _reset() async {
    final a = Scope.of(context);
    if (_pass.text != _confirm.text) {
      setState(() => _err = a.t('err_pass_match'));
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final err = a.resetPassword(_email.text, _code.text, _pass.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _err = a.t(err);
      });
      return;
    }
    final signInErr = a.signIn(_email.text, _pass.text);
    if (signInErr != null) {
      setState(() {
        _busy = false;
        _err = a.t(signInErr);
      });
      return;
    }
    await a.finishSignIn();
    if (!mounted) return;
    final fresh = a.pendingRecovery;
    Navigator.of(context).pushAndRemoveUntil(
        fadeSlide(const Shell()), (r) => r.isFirst);
    if (fresh != null) {
      await showRecoveryCode(context, a, fresh);
    }
  }
}
