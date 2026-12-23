import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Ad request settings that treat every player as a child.
///
/// The game's audience includes children and the app does not ask for an
/// age, so Google Play's Families policy requires every ad request to be
/// child-directed. With child treatment AdMob disables personalised ads and
/// remarketing and does not send the advertising ID. Ads are limited to
/// content rated G (general audiences).
RequestConfiguration childDirectedRequestConfiguration() =>
    RequestConfiguration(
      ageRestrictedTreatment: AgeRestrictedTreatment.child,
      maxAdContentRating: MaxAdContentRating.g,
    );

/// Starts the Mobile Ads SDK with [childDirectedRequestConfiguration].
///
/// The settings are applied before the SDK starts, so no ad request is ever
/// made without them. Pass `mobileAds` to replace the SDK in tests.
Future<void> initializeChildDirectedAds({MobileAds? mobileAds}) async {
  final ads = mobileAds ?? MobileAds.instance;
  await ads.updateRequestConfiguration(childDirectedRequestConfiguration());
  await ads.initialize();
}
