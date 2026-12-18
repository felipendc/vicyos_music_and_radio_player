import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';

class IAPService {
  // Singleton instance
  static final IAPService _instance = IAPService._internal();
  factory IAPService() => _instance;
  IAPService._internal();

  final InAppPurchase _iap = InAppPurchase.instance;

  // Your product ID (same as Play Console / App Store)
  static const String _productId = 'pro_version';

  StreamSubscription<List<PurchaseDetails>>? _subscription;

  bool _isAvailable = false;
  bool _isPro = false;

  late bool _isFirstTimeOpen;

  // For release version
  bool get isPro => _isPro;

  // Callback for when the purchased is restored
  void Function()? onRestoreSuccess;

  // Callback for when the purchase is succeed
  void Function()? onPurchaseSuccess;

  /// Initialize
  Future<void> init() async {
    _isAvailable = await _iap.isAvailable();

    if (!_isAvailable) {
      // debugPrint("Store not available");
      return;
    }

    await _loadFromPrefs();

    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onDone: () => _subscription?.cancel(),
      onError: (error) {
        // debugPrint("Purchase stream error: $error");
      },
    );

    // Set if this is the first time opening the app
    await _loadIsFirstTimeOpenFromPrefs();

    // Restore the purchase, if the app was opened for the first time.
    if (_isFirstTimeOpen) {
      await restore();
      await _isFirstTimeOpenToPrefs(false);
    }
  }

  // Set if the app was opened for the first time
  Future<void> _loadIsFirstTimeOpenFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isFirstTimeOpen = prefs.getBool('is_first_time_open') ?? true;
  }

  // Check if the app was opened for the first time
  Future<void> _isFirstTimeOpenToPrefs(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_first_time_open', value);
  }

  /// Load saved purchase
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isPro = prefs.getBool('is_pro') ?? false;
  }

  /// Save purchase
  Future<void> _saveToPrefs(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_pro', value);
  }

  /// Get product details
  Future<ProductDetails?> getProduct() async {
    final response = await _iap.queryProductDetails({_productId});

    if (response.notFoundIDs.isNotEmpty) {
      // debugPrint("Product not found");
      return null;
    }

    return response.productDetails.first;
  }

  /// Buy product
  Future<void> buy() async {
    final product = await getProduct();
    if (product == null) return;

    final purchaseParam = PurchaseParam(productDetails: product);

    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  /// Restore purchases
  Future<void> restore() async {
    await _iap.restorePurchases();
  }

  /// Handle updates
  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.pending) {
        // debugPrint("Purchase pending...");
      } else if (purchase.status == PurchaseStatus.error) {
        // debugPrint("Purchase error: ${purchase.error}");
      } else if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        final valid = await _verifyPurchase(purchase);

        if (valid) {
          await _saveToPrefs(true);
          _isPro = true;

          if (purchase.status == PurchaseStatus.purchased) {
            // debugPrint("Purchase successful!");
            onPurchaseSuccess?.call();

            switchingToRadioNotifier();
            rebuildHomePageFolderListNotifier(FetchingMedia.done);
          }

          // Show a snack bar if the purchase was restored
          if (purchase.status == PurchaseStatus.restored) {
            // debugPrint("Restore successful!");
            onRestoreSuccess?.call();

            switchingToRadioNotifier();
            rebuildHomePageFolderListNotifier(FetchingMedia.done);
          }
        }
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  /// VERY IMPORTANT (anti-crack basic)
  Future<bool> _verifyPurchase(PurchaseDetails purchase) async {
    // This is the place where I can validate the license in the backend (my own server)
    // (Google Play / Apple receipt validation)

    if (purchase.productID == _productId) {
      return true;
    }

    return false;
  }

  /// Dispose
  void dispose() {
    _subscription?.cancel();
  }
}
