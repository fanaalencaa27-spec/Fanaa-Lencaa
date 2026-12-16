import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final username = TextEditingController(text: 'demo');
  final password = TextEditingController(text: 'demo123');
  bool loading = false;
  String? error;

  Future<void> _login() async {
    setState(() { loading = true; error = null; });
    try {
      await AuthService().login(username.text.trim(), password.text);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF083D2B),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: const Color(0xFFFFC928), borderRadius: BorderRadius.circular(20)),
                    child: const Icon(Icons.sports_soccer, size: 54, color: Color(0xFF083D2B)),
                  ),
                  const SizedBox(height: 18),
                  const Text('BETX', style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: 3)),
                  const Text('ETHIOPIA', style: TextStyle(color: Color(0xFFFFC928), fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 5)),
                  const SizedBox(height: 34),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Welcome back', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('Sign in to your demo account', style: TextStyle(color: Colors.black54)),
                        const SizedBox(height: 20),
                        TextField(controller: username, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), labelText: 'Username', border: OutlineInputBorder())),
                        const SizedBox(height: 14),
                        TextField(controller: password, obscureText: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), labelText: 'Password', border: OutlineInputBorder())),
                        if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: const TextStyle(color: Colors.red))),
                        const SizedBox(height: 18),
                        SizedBox(width: double.infinity, height: 52, child: FilledButton(
                          onPressed: loading ? null : _login,
                          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0B7A53)),
                          child: Text(loading ? 'Signing in...' : 'Sign in'),
                        )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('DEMO ONLY - 18+ | Bet responsibly', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
