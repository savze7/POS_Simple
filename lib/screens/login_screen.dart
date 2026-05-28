import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  int _remainingSeconds = 0;
  Timer? _lockoutTimer;

  @override
  void initState() {
    super.initState();
    _checkLockout();
  }

  Future<void> _checkLockout() async {
    final prefs = await SharedPreferences.getInstance();
    final lockoutTimeMs = prefs.getInt('lockout_time') ?? 0;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (lockoutTimeMs > nowMs) {
      final diff = ((lockoutTimeMs - nowMs) / 1000).ceil();
      setState(() {
        _remainingSeconds = diff;
      });
      _startLockoutTimer(diff);
    } else {
      setState(() {
        _remainingSeconds = 0;
      });
    }
  }

  void _startLockoutTimer(int seconds) {
    _lockoutTimer?.cancel();
    _remainingSeconds = seconds;
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('lockout_time');
        await prefs.setInt('failed_attempts', 0);
        setState(() {
          _remainingSeconds = 0;
        });
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  void _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username dan Password harus diisi!')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final lockoutTimeMs = prefs.getInt('lockout_time') ?? 0;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (lockoutTimeMs > nowMs) {
      _checkLockout();
      return;
    }

    // Password must be '145' (last 3 digits of NIM 123230145)
    if (password == '145') {
      setState(() => _isLoading = true);

      await prefs.setInt('failed_attempts', 0);
      await prefs.remove('lockout_time');
      await prefs.setString('username', username);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainScreen(username: username)),
      );
    } else {
      int failedAttempts = (prefs.getInt('failed_attempts') ?? 0) + 1;
      await prefs.setInt('failed_attempts', failedAttempts);

      if (failedAttempts >= 3) {
        final lockoutExpiration = DateTime.now().millisecondsSinceEpoch + 30000; // 30 seconds
        await prefs.setInt('lockout_time', lockoutExpiration);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terlalu banyak percobaan! Login dikunci 30 detik.'),
            backgroundColor: Colors.red,
          ),
        );
        _startLockoutTimer(30);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login gagal! Sisa percobaan: ${3 - failedAttempts} kali.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _lockoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = _remainingSeconds > 0;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.point_of_sale, size: 100, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                'POS Cashier System',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please sign in to your cashier account',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _usernameController,
                enabled: !isLocked && !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                enabled: !isLocked && !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              if (isLocked) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_clock, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Sistem terkunci! Coba lagi dalam $_remainingSeconds detik.',
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: (_isLoading || isLocked) ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Login', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
