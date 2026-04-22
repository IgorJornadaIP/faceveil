import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  late Future<Offerings> _offerings;

  @override
  void initState() {
    super.initState();
    _offerings = Purchases.getOfferings();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Comprar créditos')),
        body: FutureBuilder<Offerings>(
          future: _offerings,
          builder: (_, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final pkgs = snap.data!.current?.availablePackages ?? [];
            return ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: pkgs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final p = pkgs[i];
                return Card(
                  child: ListTile(
                    title: Text(p.storeProduct.title),
                    subtitle: Text(p.storeProduct.description),
                    trailing: FilledButton(
                      onPressed: () => _buy(p),
                      child: Text(p.storeProduct.priceString),
                    ),
                  ),
                );
              },
            );
          },
        ),
      );

  Future<void> _buy(Package pkg) async {
    try {
      await Purchases.purchasePackage(pkg);
      // O webhook do RevenueCat credita photo_credits no Firestore.
      if (!mounted) return;
      Navigator.of(context).pop();
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code != PurchasesErrorCode.purchaseCancelledError && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Compra não concluída: ${e.message}')),
        );
      }
    }
  }
}
