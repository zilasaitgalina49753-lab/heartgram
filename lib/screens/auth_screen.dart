import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _busy = true; _error = null; });
    try {
      if (_register) {
        await AuthService.instance.register(
          name: _name.text, email: _email.text, password: _password.text,
        );
      } else {
        await AuthService.instance.login(_email.text, _password.text);
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFE94F91);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 82, width: 82,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF8DBB), Color(0xFF9A78EF)],
                        ),
                      ),
                      child: const Icon(Icons.favorite_rounded,
                        color: Colors.white, size: 46),
                    ),
                    const SizedBox(height: 24),
                    const Text('Heartgram',
                      style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900,
                        color: accent, letterSpacing: -1)),
                    const SizedBox(height: 6),
                    Text(_register ? 'Создай свой аккаунт' : 'Рады снова тебя видеть',
                      style: const TextStyle(color: Color(0xFF8F8290), fontSize: 16)),
                    const SizedBox(height: 28),
                    if (_register) ...[
                      TextFormField(controller: _name,
                        decoration: const InputDecoration(labelText: 'Имя пользователя'),
                        validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Введи имя минимум из 2 символов' : null),
                      const SizedBox(height: 13),
                    ],
                    TextFormField(controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (v) => (v == null || !v.contains('@'))
                        ? 'Введи правильный email' : null),
                    const SizedBox(height: 13),
                    TextFormField(controller: _password, obscureText: true,
                      decoration: const InputDecoration(labelText: 'Пароль'),
                      validator: (v) => (v == null || v.length < 6)
                        ? 'Минимум 6 символов' : null),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: accent, foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17)),
                      ),
                      child: _busy
                        ? const SizedBox(height: 20, width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(_register ? 'Создать аккаунт' : 'Войти',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    TextButton(
                      onPressed: () => setState(() { _register = !_register; _error = null; }),
                      child: Text(_register
                        ? 'Уже есть аккаунт? Войти'
                        : 'Нет аккаунта? Зарегистрироваться',
                        style: const TextStyle(color: accent)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
