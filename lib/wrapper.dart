import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_login_authentication/homepage.dart';
import 'package:flutter_firebase_login_authentication/login.dart';
import 'package:flutter_firebase_login_authentication/services/twilio_auth_service.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, firebaseSnapshot) {
          // If Firebase user is logged in (email/password)
          if (firebaseSnapshot.hasData) {
            return Homepage();
          }

          // Check for phone login session
          return FutureBuilder<bool>(
            future: TwilioAuthService.isPhoneLoggedIn(),
            builder: (context, phoneSnapshot) {
              // Still loading phone session check
              if (phoneSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              // Phone user is logged in
              if (phoneSnapshot.hasData && phoneSnapshot.data == true) {
                return Homepage();
              }

              // No one is logged in — show login screen
              return Login();
            },
          );
        },
      ),
    );
  }
}
