import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Login anônimo por padrão — substitua por email/social quando estiver pronto.
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  // RevenueCat só é inicializado se a chave for passada via --dart-define.
  // Permite abrir o app pra testar UI mesmo sem cobrança configurada.
  const rcKey = String.fromEnvironment('REVENUECAT_KEY');
  if (rcKey.isNotEmpty) {
    await Purchases.configure(
      PurchasesConfiguration(rcKey)
        ..appUserID = FirebaseAuth.instance.currentUser!.uid,
    );
  }

  runApp(const FaceVeilApp());
}
