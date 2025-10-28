import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tupu_food/api.dart';
import 'package:tupu_food/settings.dart';

class QrCodeSheet extends StatefulWidget {
  const QrCodeSheet({
    super.key,
  });

  @override
  State<QrCodeSheet> createState() => _QrCodeSheetState();
}

class _QrCodeSheetState extends State<QrCodeSheet> {
  bool _initialized = false;
  bool _hasError = false;
  late String qrCode;

  void init() async {
    if (Settings().qrCode == null || Settings().qrCode!.isEmpty) {
      if (Settings().cookie == null || Settings().cookie!.isEmpty) {
        throw Exception('No cookie found');
      } else {
        // Fetch the QR code using the cookie
        qrCode = await getQrCode(Settings().cookie!);
        if (qrCode.isEmpty) {
          setState(() {
            _hasError = true;
          });
          return;
        }
        Settings().qrCode = qrCode;
      }
    } else {
      qrCode = Settings().qrCode!;
    }
    setState(() {
      _initialized = true;
    });
  }

  @override
  void initState() {
    super.initState();
    init();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const Center(
        child: Text('Error fetching QR code'),
      );
    }
    if (!_initialized) {
      return const Center(
        child: CircularProgressIndicator(
          year2023: false,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(56.0),
      child: QrImageView(
        data: qrCode,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.H,
        eyeStyle: QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        dataModuleStyle: QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}