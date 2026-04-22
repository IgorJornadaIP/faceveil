import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/protection_service.dart';
import 'result_screen.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key, required this.image});
  final File image;

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(seconds: 18);

  // (segundo de início, mensagem). Cada bloco vale até o próximo começar.
  static const _messages = <(int, String)>[
    (0, 'Iniciando encriptação de pixels...'),
    (4, 'Tecnologia Igor IA TecEX injetando marca d\'água rastreável...'),
    (9, 'Gerando perturbação profunda contra algoritmos de IA...'),
    (14, 'Finalizando proteção e limpando rastros do servidor...'),
  ];

  late final AnimationController _ctrl;
  Future<Uint8List>? _work;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: _total)..forward();
    _work = ProtectionService(
      Uri.parse(const String.fromEnvironment('PROTECT_ENDPOINT')),
    ).protect(widget.image);
    _run();
  }

  Future<void> _run() async {
    try {
      // Espera o MAIOR entre a GPU e 18s fixos — a barra sempre dura 18s.
      final results = await Future.wait<Object>([
        _work!,
        Future.delayed(_total),
      ]);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(protectedBytes: results[0] as Uint8List),
        ),
      );
    } on NoCreditsException {
      _fail('Você ficou sem créditos. Compre mais na tela anterior.');
    } catch (e) {
      _fail('Não foi possível proteger: $e');
    }
  }

  void _fail(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _message(double t) {
    final sec = t * _total.inSeconds;
    return _messages.lastWhere((m) => sec >= m.$1).$2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) {
              final v = _ctrl.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  Text('Protegendo sua foto',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: v, minHeight: 8),
                  ),
                  const SizedBox(height: 20),
                  Text(_message(v),
                      style: Theme.of(context).textTheme.bodyLarge),
                  const Spacer(),
                  Text(
                    '${(v * 100).toInt()}%',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 48, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
