import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../providers/auth_provider.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final _formKey = GlobalKey<FormState>();

  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  bool obscurePassword = true;

  Future<void> login() async {

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth =
        context.read<AuthProvider>();

    final error = await auth.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    if (!mounted) return;

    if (error != null) {
      showMessage(error);
      return;
    }

    showMessage(
      auth.isAdmin
          ? 'Welcome Admin 👑'
          : 'Welcome Back ✨',
    );

    // ❌ No navigation here
    // Auth listener automatically redirects
  }

  Future<void> resetPassword() async {

    final email =
        emailController.text.trim();

    if (email.isEmpty) {
      showMessage(
        'Enter email first',
      );
      return;
    }

    try {
      await fb.FirebaseAuth.instance
          .sendPasswordResetEmail(
        email: email,
      );

      showMessage(
        'Password reset email sent 📧',
      );
    } catch (_) {
      showMessage(
        'Failed to send reset email',
      );
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
        ),
      );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final auth =
        context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        width: double.infinity,

        decoration:
            const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0B0B0B),
              Color(0xFF1A1A1A),
            ],
            begin:
                Alignment.topCenter,
            end:
                Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(
          child: Center(
            child:
                SingleChildScrollView(
              padding:
                  const EdgeInsets.all(
                20,
              ),

              child: Card(
                elevation: 8,

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    25,
                  ),
                ),

                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    25,
                  ),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      children: [

                        const Icon(
                          Icons.diamond,
                          size: 70,
                          color:
                              Colors.amber,
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        const Text(
                          "Abhi Jewellers",
                          style:
                              TextStyle(
                            fontSize:
                                24,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        const SizedBox(
                          height: 5,
                        ),

                        const Text(
                          "Elegance In Every Shine ✨",
                        ),

                        const SizedBox(
                          height: 30,
                        ),

                        TextFormField(
                          controller:
                              emailController,

                          keyboardType:
                              TextInputType
                                  .emailAddress,

                          validator:
                              (value) {

                            if (value ==
                                    null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return "Email required";
                            }

                            return null;
                          },

                          decoration:
                              const InputDecoration(
                            labelText:
                                "Email",
                            prefixIcon:
                                Icon(
                              Icons
                                  .email_outlined,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        TextFormField(
                          controller:
                              passwordController,

                          obscureText:
                              obscurePassword,

                          validator:
                              (value) {

                            if (value ==
                                    null ||
                                value
                                    .length <
                                    6) {
                              return "Minimum 6 characters";
                            }

                            return null;
                          },

                          decoration:
                              InputDecoration(
                            labelText:
                                "Password",

                            prefixIcon:
                                const Icon(
                              Icons
                                  .lock_outline,
                            ),

                            suffixIcon:
                                IconButton(
                              icon:
                                  Icon(
                                obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),

                              onPressed:
                                  () {
                                setState(
                                  () {
                                    obscurePassword =
                                        !obscurePassword;
                                  },
                                );
                              },
                            ),
                          ),
                        ),

                        Align(
                          alignment:
                              Alignment
                                  .centerRight,

                          child:
                              TextButton(
                            onPressed:
                                resetPassword,

                            child:
                                const Text(
                              "Forgot Password?",
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        SizedBox(
                          width:
                              double.infinity,

                          child:
                              ElevatedButton(
                            onPressed:
                                auth
                                        .isLoading
                                    ? null
                                    : login,

                            child:
                                auth.isLoading
                                    ? const SizedBox(
                                        height:
                                            20,
                                        width:
                                            20,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth:
                                              2,
                                        ),
                                      )
                                    : const Text(
                                        "Login",
                                      ),
                          ),
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [

                            const Text(
                              "Don't have account?",
                            ),

                            TextButton(
                              onPressed:
                                  () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) =>
                                            const SignupScreen(),
                                  ),
                                );
                              },

                              child:
                                  const Text(
                                "Sign Up",
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
