import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

/// Envia a foto para a Cloud Function e devolve os bytes da foto protegida.
/// Os bytes só existem em memória — nada é gravado em nenhum servidor.
class ProtectionService {
  ProtectionService(this._endpoint);
  final Uri _endpoint;

  Future<Uint8List> protect(File image) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Usuário não autenticado.');
    final token = await user.getIdToken(true);

    final req = http.MultipartRequest('POST', _endpoint)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(await http.MultipartFile.fromPath('image', image.path));

    final r = await req.send().timeout(const Duration(seconds: 45));
    if (r.statusCode == 402) throw const NoCreditsException();
    if (r.statusCode != 200) {
      throw Exception(
          'Falha (${r.statusCode}): ${await r.stream.bytesToString()}');
    }
    return Uint8List.fromList(await r.stream.toBytes());
  }
}

class NoCreditsException implements Exception {
  const NoCreditsException();
}
