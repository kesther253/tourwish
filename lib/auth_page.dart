import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _name = TextEditingController();
  bool _signUp = false, _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final auth = FirebaseAuth.instance;
      if (_signUp) {
        final cred = await auth.createUserWithEmailAndPassword(
            email: _email.text.trim(), password: _pw.text);
        await cred.user!.updateDisplayName(_name.text.trim());
        await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
          'email': _email.text.trim(),
          'name': _name.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await auth.signInWithEmailAndPassword(
            email: _email.text.trim(), password: _pw.text);
      }
    } on FirebaseAuthException catch (e) {
      final msg = {
            'email-already-in-use': '이미 가입된 이메일입니다.',
            'weak-password': '비밀번호는 6자 이상이어야 합니다.',
            'invalid-email': '이메일 형식이 올바르지 않습니다.',
            'user-not-found': '가입되지 않은 계정입니다.',
            'wrong-password': '비밀번호가 틀렸습니다.',
            'invalid-credential': '이메일 또는 비밀번호가 올바르지 않습니다.',
          }[e.code] ??
          '오류: ${e.code}';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: ListView(shrinkWrap: true, children: [
                  const Icon(Icons.travel_explore, size: 64, color: Colors.teal),
                  Text(_signUp ? '회원가입' : '로그인',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  if (_signUp)
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: '이름', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? '이름을 입력하세요' : null,
                    ),
                  if (_signUp) const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: '이메일 (ID)', border: OutlineInputBorder()),
                    validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
                        ? null
                        : '이메일 형식으로 입력하세요',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pw,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: '비밀번호', border: OutlineInputBorder()),
                    validator: (v) => (v == null || v.length < 6) ? '6자 이상 입력하세요' : null,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(_busy ? '처리 중...' : (_signUp ? '가입하기' : '로그인'))),
                  TextButton(
                      onPressed: () => setState(() => _signUp = !_signUp),
                      child: Text(_signUp ? '이미 계정이 있어요 → 로그인' : '계정이 없나요? → 회원가입')),
                ]),
              ),
            ),
          ),
        ),
      );
}
