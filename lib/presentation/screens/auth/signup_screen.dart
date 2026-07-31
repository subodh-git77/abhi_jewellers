import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() =>
      _SignupScreenState();
}

class _SignupScreenState
    extends State<SignupScreen> {

  final _formKey = GlobalKey<FormState>();

  final nameController =
      TextEditingController();

  final emailController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  bool obscurePassword = true;

  Future<void> signup() async {

    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    final auth =
        context.read<AuthProvider>();

    final error =
        await auth.signup(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    if (!mounted) return;

    if (error != null) {
      showMessage(error);
      return;
    }

    // Save additional profile data
    try {

      await auth.firestore
          .collection('users')
          .doc(auth.user!.uid)
          .set(
        {
          'name':
              nameController.text
                  .trim(),

          'phone':
              phoneController.text
                  .trim(),

          'email':
              emailController.text
                  .trim(),

          'role': 'user',

          'updatedAt':
              FieldValue
                  .serverTimestamp(),
        },
        SetOptions(
          merge: true,
        ),
      );

    } catch (_) {}

    showMessage(
      'Account created successfully 🎉',
    );

    Navigator.pop(context);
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
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final auth =
        context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration:
            const BoxDecoration(
          gradient:
              LinearGradient(
            colors: [
              Color(0xFF0B0B0B),
              Color(0xFF1A1A1A),
            ],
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
                          Icons.person_add,
                          size: 70,
                          color:
                              Colors.amber,
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        const Text(
                          "Create Account",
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
                          height: 25,
                        ),

                        TextFormField(
                          controller:
                              nameController,

                          validator:
                              (value) {

                            if (value ==
                                    null ||
                                value
                                    .trim()
                                    .isEmpty) {
                              return "Name required";
                            }

                            return null;
                          },

                          decoration:
                              const InputDecoration(
                            labelText:
                                "Full Name",
                            prefixIcon:
                                Icon(
                              Icons.person,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 15,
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
                              Icons.email,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        TextFormField(
                          controller:
                              phoneController,

                          keyboardType:
                              TextInputType
                                  .phone,

                          validator:
                              (value) {

                            if (value ==
                                    null ||
                                value
                                    .length <
                                    10) {
                              return "Enter valid phone";
                            }

                            return null;
                          },

                          decoration:
                              const InputDecoration(
                            labelText:
                                "Phone",
                            prefixIcon:
                                Icon(
                              Icons.phone,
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
                              Icons.lock,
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

                        const SizedBox(
                          height: 20,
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
                                    : signup,

                            child:
                                auth.isLoading
                                    ? const CircularProgressIndicator()
                                    : const Text(
                                        'Create Account',
                                      ),
                          ),
                        ),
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
