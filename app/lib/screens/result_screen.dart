import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.protectedBytes});
  final Uint8List protectedBytes;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _warned = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) =>
      _warned ? _buildResult() : _buildPrivacyWarning();

  Widget _buildPrivacyWarning() => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const Icon(Icons.lock_outline, size: 72),
                const SizedBox(height: 16),
                Text('Privacidade absoluta',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                const Text(
                  'Por segurança e privacidade, não guardamos suas fotos. '
                  'Salve agora no seu dispositivo, ou o arquivo será deletado '
                  'permanentemente ao fechar esta tela.',
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => setState(() => _warned = true),
                  child: const Text('Entendi, continuar'),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildResult() => Scaffold(
        appBar: AppBar(title: const Text('Foto protegida')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(widget.protectedBytes,
                        fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saved ? null : _save,
                  icon: const Icon(Icons.download),
                  label: Text(_saved ? 'Salvo na galeria' : 'Salvar agora'),
                ),
              ],
            ),
          ),
        ),
      );

  Future<void> _save() async {
    await Gal.putImageBytes(widget.protectedBytes);
    if (!mounted) return;
    setState(() => _saved = true);
  }
}
