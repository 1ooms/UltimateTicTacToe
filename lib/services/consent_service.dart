import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Thrown when Google's consent service fails, for example when the device is
/// offline or no consent message is configured in AdMob.
class ConsentException implements Exception {
  const ConsentException(this.message);

  final String message;

  @override
  String toString() => 'ConsentException: $message';
}

/// Wrapper around Google's User Messaging Platform (UMP).
///
/// UMP decides whether the user must be asked for ad consent (for example in
/// the European Economic Area and the UK) and shows the consent message that
/// is set up under Privacy & messaging in AdMob. This class turns its
/// callbacks into futures so it can be replaced by a fake in tests.
class ConsentService {
  const ConsentService();

  /// Fetches the user's current consent requirements from Google.
  Future<void> requestConsentInfoUpdate() {
    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      completer.complete,
      (error) => completer.completeError(ConsentException(error.message)),
    );
    return completer.future;
  }

  /// Shows the consent form if the user still has to answer it.
  Future<void> loadAndShowConsentFormIfRequired() {
    final completer = Completer<void>();
    ConsentForm.loadAndShowConsentFormIfRequired(
      (error) => _completeForm(completer, error),
    );
    return completer.future;
  }

  /// Whether ads may be requested with the consent given so far.
  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();

  /// Whether the app must let the user change their consent later.
  Future<bool> isPrivacyOptionsRequired() async {
    final status = await ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus();
    return status == PrivacyOptionsRequirementStatus.required;
  }

  /// Shows the form where the user can review or change their consent.
  Future<void> showPrivacyOptionsForm() {
    final completer = Completer<void>();
    ConsentForm.showPrivacyOptionsForm(
      (error) => _completeForm(completer, error),
    );
    return completer.future;
  }

  void _completeForm(Completer<void> completer, FormError? error) {
    if (error == null) {
      completer.complete();
    } else {
      completer.completeError(ConsentException(error.message));
    }
  }
}
