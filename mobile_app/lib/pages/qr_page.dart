import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrPage extends StatelessWidget {
  const QrPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final data = jsonEncode({
      'uid': user?.uid,
      'email': user?.email,
      'dataHora': DateTime.now().toIso8601String()
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Seu QR Code')),
      body: Center(
        child: QrImageView(
          data: data,
          size: 250,
        ),
      ),
    );
  }
}