import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ultimate_tic_tac_toe/services/consent_service.dart';

/// Gathers ad consent and tells the app when ads may be requested.
///
/// The Mobile Ads SDK is only initialized once consent allows it, so users in
/// regions that require consent are asked before any ad request is made.
class ConsentController {
  /// Creates a controller that uses `consentService` to gather consent and
  /// calls [initializeAds] once ads are allowed.
  ConsentController({
    this._consentService = const ConsentService(),
    Future<void> Function()? initializeAds,
  }) : _initializeAds = initializeAds ?? _initializeMobileAds;

  /// The controller the app uses.
  static final ConsentController instance = ConsentController();

  final ConsentService _consentService;
  final Future<void> Function() _initializeAds;
  Future<void>? _adsInitialization;

  /// Whether ads may be requested. Banners wait for this to become true.
  final ValueNotifier<bool> canRequestAds = ValueNotifier<bool>(false);

  /// Whether the settings screen must offer a way to change consent.
  final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier<bool>(false);

  static Future<void> _initializeMobileAds() async {
    await MobileAds.instance.initialize();
  }

  /// Updates the consent status and shows the consent form if needed.
  ///
  /// Call this at every app start. Consent from an earlier session is applied
  /// first, so ads can start while the update is still running. Errors are
  /// logged instead of thrown, which leaves ads off unless earlier consent
  /// allows them.
  Future<void> gatherConsent() async {
    try {
      await _refreshCanRequestAds();
      await _consentService.requestConsentInfoUpdate();
      await _consentService.loadAndShowConsentFormIfRequired();
      await _refreshCanRequestAds();
      privacyOptionsRequired.value = await _consentService
          .isPrivacyOptionsRequired();
    } on Exception catch (error, stackTrace) {
      _logError('Could not gather ad consent', error, stackTrace);
    }
  }

  /// Shows the form where the user can review or change their consent.
  Future<void> showPrivacyOptions() async {
    try {
      await _consentService.showPrivacyOptionsForm();
      await _refreshCanRequestAds();
    } on Exception catch (error, stackTrace) {
      _logError('Could not show privacy options', error, stackTrace);
    }
  }

  Future<void> _refreshCanRequestAds() async {
    final allowed = await _consentService.canRequestAds();
    if (allowed) await (_adsInitialization ??= _initializeAds());
    canRequestAds.value = allowed;
  }

  void _logError(String message, Object error, StackTrace stackTrace) {
    developer.log(
      message,
      name: 'ConsentController',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
