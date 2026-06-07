import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _auth = FirebaseAuth.instance;

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;

  String? _errorMessage;

  Future<void> _submitAuthForm() async {
    setState(() {
      _errorMessage = null;
    });

    String email = _emailController.text.trim();

    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = "Email dan Password wajib diisi";
      });
      return;
    }

    try {
      setState(() {
        _isLoading = true;
      });

      if (_isLogin) {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (e) {
      print("Error Code : ${e.code}");
      print("Error Message : ${e.message}");

      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      print(e);

      setState(() {
        _errorMessage = "Terjadi kesalahan";
      });
    }

    setState(() {
      _isLoading = false;
    });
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
      appBar: AppBar(title: Text(_isLogin ? "Login" : "Registrasi")),

      body: Center(
        child: Card(
          margin: const EdgeInsets.all(20),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Password"),
                ),

                const SizedBox(height: 15),

                if (_errorMessage != null)
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),

                const SizedBox(height: 15),

                ElevatedButton(
                  onPressed: _isLoading ? null : _submitAuthForm,

                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : Text(_isLogin ? "Login" : "Registrasi"),
                ),

                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin;

                      _errorMessage = null;
                    });
                  },

                  child: Text(
                    _isLogin ? "Buat akun baru" : "Sudah punya akun?",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
