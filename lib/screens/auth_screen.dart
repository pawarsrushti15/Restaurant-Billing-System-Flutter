import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';


class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() {
    return _AuthScreenState();
  }
}

class _AuthScreenState extends State<AuthScreen> {
final firebaseAuth = FirebaseAuth.instance;
  bool _isLogin = true;
  String email = '';
  String password = '';
  String username = '';
  bool _isAuthenticating = false;

  final form = GlobalKey<FormState>();

  void onSaved() async {
    bool isValid = form.currentState!.validate();

    if (!isValid) {
      return;
    }
    form.currentState!.save();
    setState(() {
      _isAuthenticating = true;
    });
    try {
      if (_isLogin) {
        // ignore: unused_local_variable
        final userCredentials = await firebaseAuth.signInWithEmailAndPassword(
            email: email, password: password);
      } else {
        final userCredentials = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: password);

            await FirebaseFirestore.instance.collection('users').doc(userCredentials.user!.uid).set({
              'username' : username,
              'email' : email,
            });
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text("Authentication Failed"),
              content: Text('Something went wrong ! ${error.toString()}'),
              actions: [
                ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("OK"))
              ],
            );
          },
        );
      }
    }
    setState(() {
      _isAuthenticating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
              Color.fromARGB(255, 243, 237, 249),
              Color.fromARGB(255, 204, 160, 252)
            ])),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Image.asset(
                'assets/images/logo.png',
                scale: 10,
              ),
              Card(
                  margin: const EdgeInsets.all(20),
                  color: Colors.black54,
                  child: SingleChildScrollView(
                    child: Form(
                      key: form,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            if (!_isLogin)
                              TextFormField(
                                decoration: const InputDecoration(
                                    label: Text("Username :")),
                                style: const TextStyle(color: Colors.white),
                                validator: (value) {
                                  if (value == null ||
                                      value.trim().length < 4) {
                                    return 'Username should have atleast 4 characters';
                                  }
                                  return null;
                                },
                                onSaved: (newValue) {
                                  username = newValue!;
                                },
                              ),
                            TextFormField(
                              decoration: const InputDecoration(
                                label: Text("Email :"),
                              ),
                              style: const TextStyle(color: Colors.white),
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty ||
                                    !value.contains("@")) {
                                  return 'Enter a valid email !';
                                }
                                return null;
                              },
                              onSaved: (newValue) {
                                email = newValue!;
                              },
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              textCapitalization: TextCapitalization.none,
                            ),
                            TextFormField(
                              decoration: const InputDecoration(
                                  label: Text("Password :")),
                              textCapitalization: TextCapitalization.none,
                              style: const TextStyle(color: Colors.white),
                              autocorrect: false,
                              obscureText: true,
                              validator: (value) {
                                if (value == null || value.trim().length < 6) {
                                  return 'Password should be more than 6 characters !';
                                }
                                return null;
                              },
                              onSaved: (newValue) {
                                password = newValue!;
                              },
                            ),
                            const SizedBox(
                              height: 25,
                            ),
                            ElevatedButton(
                              onPressed: _isAuthenticating ? () {} : onSaved,
                              child: _isAuthenticating
                                  ? const CircularProgressIndicator()
                                  : Text(
                                      _isLogin ? "Login" : "Signup",
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall!
                                          .copyWith(
                                              fontSize: 17,
                                              fontWeight: FontWeight.normal),
                                    ),
                            ),
                            TextButton(
                                onPressed: () {
                                  setState(() {
                                    _isLogin = !_isLogin;
                                  });
                                },
                                child: Text(_isLogin
                                    ? "Create account."
                                    : "Already have an account."))
                          ],
                        ),
                      ),
                    ),
                  ))
            ],
          ),
        ),
      ),
    );
  }
}
