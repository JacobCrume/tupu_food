import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tupu_food/api.dart';
import 'package:tupu_food/main.dart';
import 'package:tupu_food/settings.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome to Tupu Food',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              "The unofficial app for Tupuānuku's food service",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PhoneNumberPage(),
                  ),
                );
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Get Started'),
            ),
          ],
        ),
      ),
    );
  }
}

class PhoneNumberPage extends StatefulWidget {
  const PhoneNumberPage({super.key});

  @override
  State<PhoneNumberPage> createState() => _PhoneNumberPageState();
}

class _PhoneNumberPageState extends State<PhoneNumberPage> {
  final TextEditingController _phoneNumberController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Enter your phone number',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                "We'll send you a text code to sign in",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _phoneNumberController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'e.g. 0212345678',
                  labelText: 'Phone Number',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(140, 40)),
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                  });
                  sendAuthCode(_phoneNumberController.text).then((response) {
                    setState(() {
                      _isLoading = false;
                    });
                    if (response == 200) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VerificationCodePage(
                            phoneNumber: _phoneNumberController.text,
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('The app encountered an error while sending the code. Please try again later.')),
                      );
                    }
                  });
                },
                child: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          year2023: false,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : const Text('Send Code'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VerificationCodePage extends StatefulWidget {
  const VerificationCodePage({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  State<VerificationCodePage> createState() => _VerificationCodePageState();
}

class _VerificationCodePageState extends State<VerificationCodePage> {
  final TextEditingController _verificationCodeController =
      TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Enter verification code',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                "You should have received a text with a 6 digit code",
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                width: 260,
                child: TextField(
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 11,
                  // 6 digits + 2 dashes
                  style: const TextStyle(
                    letterSpacing: 2,
                    fontFamily: 'monospace',
                    fontSize: 20,
                  ),
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                    hintText: 'X-X-X-X-X-X',
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _VerificationCodeFormatter(),
                  ],
                  onChanged: (value) {
                    // Store only the digits in the controller
                    _verificationCodeController.text = value.replaceAll(
                      '-',
                      '',
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(140, 40)),
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                  });
                  verifyAuthCode(_verificationCodeController.text, widget.phoneNumber).then((response) {
                    setState(() {
                      _isLoading = false;
                    });
                    if (response.isNotEmpty) {
                      Settings().cookie = response;
                      getQrCode(response).then((qrCode) {
                        Settings().qrCode = qrCode;
                      });
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FinalPage(),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('The app encountered an error while verifying the code. Please try again later.')),
                      );
                    }
                  });
                },
                child: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          year2023: false,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : const Text('Verify'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerificationCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Filter to digits only
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Format X-X-X-X-X-X
    final formattedValue = StringBuffer();
    for (int i = 0; i < digitsOnly.length && i < 6; i++) {
      if (i > 0) {
        formattedValue.write('-');
      }
      formattedValue.write(digitsOnly[i]);
    }

    return TextEditingValue(
      text: formattedValue.toString(),
      selection: TextSelection.collapsed(offset: formattedValue.length),
    );
  }
}

class FinalPage extends StatelessWidget {
  const FinalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              "We've successfully logged you in",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MainPage(),
                  ),
                  (Route<dynamic> route) => false,
                );
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Finish'),
            ),
          ],
        ),
      ),
    );
  }
}
