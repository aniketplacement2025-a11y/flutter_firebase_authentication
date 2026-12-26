import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_login_authentication/services/twilio_auth_service.dart';
import 'package:flutter_firebase_login_authentication/wrapper.dart';
import 'package:get/get.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final user = FirebaseAuth.instance.currentUser;
  String? phoneNumber;

  @override
  void initState() {
    super.initState();
    _loadPhoneNumber();
  }

  Future<void> _loadPhoneNumber() async {
    final phone = await TwilioAuthService.getPhoneNumber();
    if (mounted) {
      setState(() => phoneNumber = phone);
    }
  }

  /// Sign out from both Firebase and phone session
  signout() async {
    await FirebaseAuth.instance.signOut();
    await TwilioAuthService.phoneLogout();
    Get.offAll(() => const Wrapper());
  }

  /// Display identifier: email for email users, phone for phone users
  String get userIdentifier {
    if (user != null && user!.email != null) {
      return user!.email!;
    }
    if (phoneNumber != null) {
      return phoneNumber!;
    }
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("HomePage"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              user != null ? Icons.email : Icons.phone_android,
              size: 60,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 16),
            Text(
              "Welcome!",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              userIdentifier,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (() => signout()),
        child: Icon(Icons.logout_rounded),
      ),
    );
  }
}
