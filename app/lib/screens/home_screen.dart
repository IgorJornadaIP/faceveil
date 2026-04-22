import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/credit_service.dart';
import 'processing_screen.dart';
import 'purchase_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final credits = CreditService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('FaceVeil'),
        actions: [
          StreamBuilder<int>(
            stream: credits.watchCredits(),
            builder: (_, s) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('${s.data ?? 0} fotos')),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Text('Proteja suas fotos contra IA',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            const Text(
              'Marca d\'água invisível + camada de proteção contra cópia por IA. '
              'Suas fotos nunca são armazenadas nos nossos servidores.',
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => _pickAndProtect(context),
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Proteger uma foto'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PurchaseScreen()),
              ),
              child: const Text('Comprar créditos'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndProtect(BuildContext context) async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 95);
    if (picked == null || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProcessingScreen(image: File(picked.path)),
      ),
    );
  }
}
