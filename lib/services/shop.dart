import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'store.dart';

/// The single one-time purchase. Create a non-consumable product with this
/// ID in Play Console before release.
const premiumProductId = 'premium';

class Shop extends ChangeNotifier {
  Shop(this._store);

  final Store _store;
  StreamSubscription<List<PurchaseDetails>>? _updates;
  ProductDetails? product;
  bool buying = false;

  /// Connects to Google Play and picks up purchases made on other devices.
  Future<void> start() async {
    _updates ??= InAppPurchase.instance.purchaseStream.listen(_onPurchases);
    await load();
    if (product != null && !_store.premium) await restore();
  }

  Future<bool> load() async {
    if (product != null) return true;
    try {
      if (!await InAppPurchase.instance.isAvailable()) return false;
      final found = await InAppPurchase.instance.queryProductDetails({
        premiumProductId,
      });
      product = found.productDetails.firstOrNull;
      notifyListeners();
    } catch (_) {
      return false;
    }
    return product != null;
  }

  Future<void> buy() async {
    final p = product;
    if (p == null || buying) return;
    buying = true;
    notifyListeners();
    try {
      final opened = await InAppPurchase.instance.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
      if (!opened) _stopBuying();
    } catch (_) {
      _stopBuying();
    }
  }

  /// Asks Play for earlier purchases. True if Premium is active afterwards.
  Future<bool> restore() async {
    try {
      await InAppPurchase.instance.restorePurchases();
      // Results arrive on the stream; give them a moment.
      for (var i = 0; i < 20 && !_store.premium; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    } catch (_) {
      return _store.premium;
    }
    return _store.premium;
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID == premiumProductId &&
          (p.status == PurchaseStatus.purchased ||
              p.status == PurchaseStatus.restored)) {
        _store.update(() => _store.premium = true);
      }
      // Google refunds purchases that are not acknowledged within three days.
      if (p.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(p);
      }
    }
    _stopBuying();
  }

  void _stopBuying() {
    buying = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _updates?.cancel();
    super.dispose();
  }
}
