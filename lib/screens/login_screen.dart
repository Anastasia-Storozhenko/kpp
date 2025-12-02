import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // <--- Додано імпорт
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';
import 'profile_screen.dart';
import '../bloc/settings/settings_bloc.dart';   // <--- Додано імпорт
import '../bloc/settings/settings_event.dart';  // <--- Додано імпорт

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _emailError = '';
  String _passwordError = '';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  void _logScreenView() async {
    try {
      await analytics.logScreenView(screenName: 'LoginScreen', screenClass: 'LoginScreen');
    } catch (e) {
      print('Error logging screen view: $e');
    }
  }

  Future<void> _validateAndSubmit() async {
    if (_formKey.currentState!.validate()) {
      try {
        final userCredential = await _auth.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        // --- ВАЖЛИВА ЧАСТИНА: ЗАВАНТАЖЕННЯ НАЛАШТУВАНЬ ---
        if (mounted && userCredential.user != null) {
          context.read<SettingsBloc>().add(LoadSettingsEvent(userCredential.user!.uid));
        }
        // -------------------------------------------------



        await Sentry.captureMessage('User logged in successfully', level: SentryLevel.info);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login successful!'), backgroundColor: Colors.green, duration: Duration(seconds: 1)),
        );

        await Future.delayed(const Duration(milliseconds: 500)); // Коротка затримка, щоб налаштування встигли підтягнутись

        if (!mounted) return;
        // Переходимо (pushReplacement, щоб не можна було повернутись назад на логін)
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));

      } on FirebaseAuthException catch (e) {
        setState(() {
          _passwordError = e.message ?? 'Invalid email or password';
        });
        await Sentry.captureException(e, stackTrace: StackTrace.current);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.message}'), backgroundColor: Colors.red, duration: Duration(seconds: 2)),
        );
      } catch (e) {
        setState(() {
          _passwordError = 'An unexpected error occurred';
        });
        await Sentry.captureException(e, stackTrace: StackTrace.current);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An unexpected error occurred'), backgroundColor: Colors.red, duration: Duration(seconds: 2)),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _logScreenView();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD5C1C1), // Якщо хочете адаптивний фон, можна змінити на Theme.of(context).scaffoldBackgroundColor
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('ArtGallery', style: TextStyle(fontSize: 32, color: Colors.white)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Form(
                  key: _formKey,
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      children: [
                        const Text('Log in to ArtGallery', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
                        const SizedBox(height: 30),
                        CustomTextField(
                          hintText: 'Email',
                          controller: _emailController,
                          errorText: _emailError,
                          hasError: _emailError.isNotEmpty,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Email is required';
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return 'Enter a valid email';
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        CustomTextField(
                          hintText: 'Password',
                          obscureText: true,
                          controller: _passwordController,
                          errorText: _passwordError,
                          hasError: _passwordError.isNotEmpty,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Password is required';
                            if (value.length < 8) return 'Password must be at least 8 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 30),
                        CustomButton(text: 'LOG IN', onPressed: _validateAndSubmit),
                        const SizedBox(height: 15),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => WelcomeScreen())),
                          child: const Text('Back', style: TextStyle(color: Colors.black, fontSize: 16)),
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
    );
  }
}