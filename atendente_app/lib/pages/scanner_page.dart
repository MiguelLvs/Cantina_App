import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  bool _processing = false;

  Future<void> registrarRefeicao(Map<String, dynamic> dados) async {
    final db = FirebaseFirestore.instance;
    final dataHora = DateTime.now();

    await db.collection('refeicoes').add({
      'alunoUid': dados['uid'],
      'alunoEmail': dados['email'],
      'dataHora': dataHora.toIso8601String(),
      'status': 'consumida',
    });
  }

  void onDetect(BarcodeCapture capture) async {
    if (_processing) return;
    _processing = true;

    final barcode = capture.barcodes.first;
    try {
      final dados = jsonDecode(barcode.rawValue ?? '{}');
      await registrarRefeicao(dados);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Refeição registrada: ${dados['email']} (${DateFormat.Hm().format(DateTime.now())})',
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('QR inválido')));
    } finally {
      await Future.delayed(const Duration(seconds: 2));
      _processing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leitor de QR - Cantina')),
      body: MobileScanner(
        onDetect: onDetect,
        fit: BoxFit.cover,
      ),
    );
  }
}