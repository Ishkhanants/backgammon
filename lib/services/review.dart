import 'package:in_app_review/in_app_review.dart';

import 'store.dart';

/// Asks for a Play rating once, after the player's fifth match win. Returns
/// whether the request was made; Play decides if anything is shown.
Future<bool> askForReview(Store store) async {
  if (store.reviewAsked || store.unlockWins < 5) return false;
  store.update(() => store.reviewAsked = true);
  try {
    if (!await InAppReview.instance.isAvailable()) return false;
    await InAppReview.instance.requestReview();
    return true;
  } catch (_) {
    return false;
  }
}
