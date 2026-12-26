import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_login_authentication/forgot.dart';
import 'package:flutter_firebase_login_authentication/phone_login.dart';
import 'package:flutter_firebase_login_authentication/signup.dart';
import 'package:get/get.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  signIn() async{
    await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text,
        password: password.text
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Login"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          TextField(
            controller: email,
            decoration: InputDecoration(hintText: 'Enter email'),
          ),
          TextField(
            controller: password,
            decoration: InputDecoration(hintText: 'Enter password'),
          ),

          ElevatedButton(
              onPressed: (() => signIn()),
              child: Text("Login"),
          ),

          SizedBox(height: 30),

          ElevatedButton(
            onPressed: (() => Get.to(Signup())),
            child: Text("Register Now"),
          ),

          SizedBox(height: 30),

          ElevatedButton(
            onPressed: (() => Get.to(Forgot())),
            child: Text("Forgot Password"),
          ),

          SizedBox(height: 30),

          // ── NEW: Phone Login Button ──
          SizedBox(
            width: double.infinity,
            height: 45,
            child: OutlinedButton.icon(
              onPressed: () => Get.to(() => const PhoneLogin()),
              icon: const Icon(Icons.phone, color: Colors.deepPurple),
              label: const Text(
                "Login with Phone",
                style: TextStyle(color: Colors.deepPurple),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.deepPurple),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
     ),
    );
  }
}
