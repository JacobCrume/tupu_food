import 'package:flutter/material.dart';
import 'package:tupu_food/settings.dart';
import 'package:tupu_food/pages/login.dart';

class ErrorPage extends StatelessWidget {
  final String message;

  const ErrorPage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
          FilledButton(
            onPressed: () {
              Settings().qrCode = null;
              Settings().cookie = null;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const WelcomePage(),
                ),
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}