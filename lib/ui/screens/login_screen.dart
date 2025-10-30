import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  bool _remember = false;
  bool _loading = false;
  String _email = '';
  String _password = '';
  String? _error;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // gradient bg
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 255, 255, 255), Color(0xFF754E99)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Center(
            child: SizedBox(
              width: size.width < 900 ? size.width * .95 : 900,
              child: Row(
                children: [
                  if (size.width > 950)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          "Empower your clinic.\nManage everything in one dashboard.",
                          style: TextStyle(
                            color: const Color.fromARGB(255, 111, 30, 170).withOpacity(.95),
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.75),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12.withOpacity(.2),
                            blurRadius: 18,
                          )
                        ],
                      ),
                      child: Form(
                        key: _form,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Center(
  child: Image.asset(
    'assets/images/babyama_logo.png',
    height: 120,
  ),
),

                            const SizedBox(height: 8),
                            Text('',
                                style: TextStyle(
                                    color: AppColors.primary.withOpacity(.8),
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 18),
                            TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                filled: true,
                              ),
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Enter email' : null,
                              onSaved: (v) => _email = v!.trim(),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                filled: true,
                              ),
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Enter password'
                                  : null,
                              onSaved: (v) => _password = v!.trim(),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Checkbox(
                                  value: _remember,
                                  onChanged: (v) =>
                                      setState(() => _remember = v ?? false),
                                ),
                                const Text('Remember Me'),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    // TODO: forgot password flow
                                  },
                                  child: const Text('Forgot Password?'),
                                ),
                              ],
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 6),
                              Text(_error!,
                                  style: const TextStyle(color: Colors.red)),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Login',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      ),
                              ),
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
        ],
      ),
    );
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    _form.currentState!.save();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).signIn(_email, _password);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}

extension on Color? {
  Color? withOpacity(double opacity) {
    return null;
  }
}

class AppColors {
  static Color? get primary => null;
  
  static Color? get bg => null;
}
