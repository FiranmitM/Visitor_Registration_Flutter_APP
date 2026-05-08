import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../services/app_state.dart';
import '../widgets/widgets.dart';

class AuthShell extends StatelessWidget {
  final Widget child;
  final String title;
  final String subtitle;

  const AuthShell({
    super.key,
    required this.child,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07131D), AppColors.deepNavy, Color(0xFF0A1620)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [AppColors.gold, Color(0xFFFFA500)]),
                    ),
                    child: const CircleAvatar(
                      backgroundColor: Color(0xFF0B1D2A),
                      child: Icon(Icons.verified_user, color: AppColors.gold, size: 32),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('NIVRS', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.gold, letterSpacing: 2)),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withAlpha(20)),
                      color: const Color(0xFF162230),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withAlpha(80), blurRadius: 40, offset: const Offset(0, 10)),
                        BoxShadow(color: AppColors.teal.withAlpha(15), blurRadius: 60, offset: const Offset(0, 0)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 4),
                        Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.white.withAlpha(150))),
                        const SizedBox(height: 24),
                        child,
                        const SizedBox(height: 16),
                        const Divider(color: Colors.white12, height: 1),
                        const SizedBox(height: 16),
                        Center(
                          child: GestureDetector(
                            onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.teal.withAlpha(60)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.home, color: AppColors.teal, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Go to Home',
                                    style: TextStyle(color: AppColors.teal, fontSize: 14, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_usernameCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() => _error = 'Please enter username and password.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final appState = Provider.of<AppState>(context, listen: false);
      final err = await appState.login(_usernameCtrl.text.trim(), _passwordCtrl.text);
      if (err != null) {
        setState(() => _error = err);
      } else {
        if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Welcome Back',
      subtitle: 'Sign in to continue to NIVRS',
      child: Column(
        children: [
          if (_error != null)
            Container(
              width: double.infinity, padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.withAlpha(60)),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
            ),
          TextField(
            controller: _usernameCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Username',
              prefixIcon: const Icon(Icons.person, color: Colors.white54),
              filled: true, fillColor: Colors.white.withAlpha(20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withAlpha(25))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withAlpha(25))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.teal, width: 2)),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordCtrl,
            obscureText: true,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock, color: Colors.white54),
              filled: true, fillColor: Colors.white.withAlpha(20),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withAlpha(25))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withAlpha(25))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.teal, width: 2)),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text('Forgot Password?', style: TextStyle(color: AppColors.teal, fontSize: 13)),
            ),
          ),
          const SizedBox(height: 8),
          GradientButton(
            label: _loading ? 'Signing in...' : 'Sign In',
            icon: Icons.login,
            onPressed: _loading ? null : _login,
            disabled: _loading,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Don't have an account?", style: TextStyle(color: Colors.white.withAlpha(150), fontSize: 13)),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/signup'),
                child: const Text('Sign Up', style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _fullNameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '30');
  final _birthPlaceCtrl = TextEditingController();
  final _currentLivingCtrl = TextEditingController();
  final _jobTitleCtrl = TextEditingController();
  final _fayidaCtrl = TextEditingController();
  String _selectedRole = 'security';
  bool _loading = false;
  String? _error;
  String? _kebelePhoto;

  final _roles = ['manager', 'security', 'network', 'waiter'];

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _fullNameCtrl.dispose();
    _ageCtrl.dispose();
    _birthPlaceCtrl.dispose();
    _currentLivingCtrl.dispose();
    _jobTitleCtrl.dispose();
    _fayidaCtrl.dispose();
    super.dispose();
  }

  String humanRole(String role) => RoleLabels.labels[role] ?? role;

  Future<void> _signup() async {
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      setState(() => _error = 'Passwords do not match. Please try again.');
      return;
    }
    if (_usernameCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty || _fullNameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please fill in all required fields.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final appState = Provider.of<AppState>(context, listen: false);
      final err = await appState.signup({
        'username': _usernameCtrl.text.trim(),
        'password': _passwordCtrl.text,
        'fullName': _fullNameCtrl.text.trim(),
        'age': int.tryParse(_ageCtrl.text) ?? 30,
        'birthPlace': _birthPlaceCtrl.text.trim(),
        'currentLiving': _currentLivingCtrl.text.trim(),
        'companyName': 'Innovii Digital Services PLC',
        'jobTitle': _jobTitleCtrl.text.trim(),
        'fayidaNumber': _fayidaCtrl.text.trim().isEmpty ? null : _fayidaCtrl.text.trim(),
        'kebeleIdPhoto': _kebelePhoto,
        'role': _selectedRole,
      });
      if (err != null) {
        setState(() => _error = err);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account created! Awaiting super admin approval.'), backgroundColor: Colors.green),
          );
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Create Account',
      subtitle: 'Register as an NIVRS administrator',
      child: Column(
        children: [
          if (_error != null)
            Container(
              width: double.infinity, padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(30), borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.withAlpha(60)),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
            ),
          Row(
            children: [
              Expanded(child: InputField(label: 'Full name', controller: _fullNameCtrl)),
              const SizedBox(width: 12),
              Expanded(child: InputField(label: 'Username', controller: _usernameCtrl)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: InputField(label: 'Password', controller: _passwordCtrl, obscure: true)),
              const SizedBox(width: 12),
              Expanded(child: InputField(label: 'Confirm password', controller: _confirmPasswordCtrl, obscure: true)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: InputField(label: 'Age', controller: _ageCtrl, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: InputField(label: 'Job title', controller: _jobTitleCtrl)),
            ],
          ),
          const SizedBox(height: 16),
          InputField(label: 'Birth place', controller: _birthPlaceCtrl),
          const SizedBox(height: 16),
          InputField(label: 'Current living', controller: _currentLivingCtrl),
          const SizedBox(height: 16),
          SelectField(
            label: 'Role',
            value: _selectedRole,
            options: _roles,
            onChanged: (v) => setState(() => _selectedRole = v),
            labels: {for (final r in _roles) r: humanRole(r)},
          ),
          const SizedBox(height: 16),
          InputField(label: 'Fayida number (optional)', controller: _fayidaCtrl),
          const SizedBox(height: 24),
          GradientButton(
            label: _loading ? 'Creating account...' : 'Create account',
            icon: Icons.person_add,
            onPressed: _loading ? null : _signup,
            disabled: _loading,
            colors: [AppColors.gold, const Color(0xFFFFA500)],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Already have an account?", style: TextStyle(color: Colors.white.withAlpha(150), fontSize: 13)),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Sign In', style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
