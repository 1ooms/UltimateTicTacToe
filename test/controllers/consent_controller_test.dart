import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_tic_tac_toe/controllers/consent_controller.dart';
import 'package:ultimate_tic_tac_toe/services/consent_service.dart';

class FakeConsentService implements ConsentService {
  FakeConsentService({
    this.canRequest = false,
    this.consentGivenInForm = false,
    this.updateFails = false,
    this.privacyOptionsRequired = false,
  });

  bool canRequest;
  bool consentGivenInForm;
  bool updateFails;
  bool privacyOptionsRequired;
  bool? canRequestAfterPrivacyForm;
  int formShownCount = 0;
  int privacyFormShownCount = 0;

  @override
  Future<void> requestConsentInfoUpdate() async {
    if (updateFails) throw const ConsentException('offline');
  }

  @override
  Future<void> loadAndShowConsentFormIfRequired() async {
    formShownCount++;
    if (consentGivenInForm) canRequest = true;
  }

  @override
  Future<bool> canRequestAds() async => canRequest;

  @override
  Future<bool> isPrivacyOptionsRequired() async => privacyOptionsRequired;

  @override
  Future<void> showPrivacyOptionsForm() async {
    privacyFormShownCount++;
    canRequest = canRequestAfterPrivacyForm ?? canRequest;
  }
}

void main() {
  late FakeConsentService consentService;
  late int adsInitializedCount;

  ConsentController createController() => ConsentController(
    consentService: consentService,
    initializeAds: () async => adsInitializedCount++,
  );

  setUp(() => adsInitializedCount = 0);

  group('gatherConsent', () {
    test('allows ads after the user gives consent in the form', () async {
      consentService = FakeConsentService(consentGivenInForm: true);
      final controller = createController();

      await controller.gatherConsent();

      expect(consentService.formShownCount, 1);
      expect(controller.canRequestAds.value, isTrue);
      expect(adsInitializedCount, 1);
    });

    test('keeps ads off while consent is missing', () async {
      consentService = FakeConsentService();
      final controller = createController();

      await controller.gatherConsent();

      expect(controller.canRequestAds.value, isFalse);
      expect(adsInitializedCount, 0);
    });

    test('uses consent from an earlier session when offline', () async {
      consentService = FakeConsentService(canRequest: true, updateFails: true);
      final controller = createController();

      await controller.gatherConsent();

      expect(consentService.formShownCount, 0);
      expect(controller.canRequestAds.value, isTrue);
      expect(adsInitializedCount, 1);
    });

    test('completes without throwing when the update fails', () async {
      consentService = FakeConsentService(updateFails: true);
      final controller = createController();

      await expectLater(controller.gatherConsent(), completes);
      expect(controller.canRequestAds.value, isFalse);
    });

    test('initializes ads only once', () async {
      consentService = FakeConsentService(canRequest: true);
      final controller = createController();

      await controller.gatherConsent();
      await controller.gatherConsent();

      expect(adsInitializedCount, 1);
    });

    test('reports when privacy options must be offered', () async {
      consentService = FakeConsentService(privacyOptionsRequired: true);
      final controller = createController();

      await controller.gatherConsent();

      expect(controller.privacyOptionsRequired.value, isTrue);
    });
  });

  group('showPrivacyOptions', () {
    test('shows the form and applies withdrawn consent', () async {
      consentService = FakeConsentService(canRequest: true);
      final controller = createController();
      await controller.gatherConsent();
      consentService.canRequestAfterPrivacyForm = false;

      await controller.showPrivacyOptions();

      expect(consentService.privacyFormShownCount, 1);
      expect(controller.canRequestAds.value, isFalse);
    });
  });
}
