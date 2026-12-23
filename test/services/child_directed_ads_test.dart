import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ultimate_tic_tac_toe/services/child_directed_ads.dart';

class FakeMobileAds implements MobileAds {
  final List<String> calls = [];
  RequestConfiguration? requestConfiguration;

  @override
  Future<void> updateRequestConfiguration(
    RequestConfiguration requestConfiguration,
  ) async {
    calls.add('updateRequestConfiguration');
    this.requestConfiguration = requestConfiguration;
  }

  @override
  Future<InitializationStatus> initialize() async {
    calls.add('initialize');
    return InitializationStatus({});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('every ad request gets child treatment and G-rated ads only', () {
    final configuration = childDirectedRequestConfiguration();

    expect(configuration.ageRestrictedTreatment, AgeRestrictedTreatment.child);
    expect(configuration.maxAdContentRating, MaxAdContentRating.g);
  });

  test('applies the child-directed settings before starting the SDK', () async {
    final mobileAds = FakeMobileAds();

    await initializeChildDirectedAds(mobileAds: mobileAds);

    expect(mobileAds.calls, ['updateRequestConfiguration', 'initialize']);
    expect(
      mobileAds.requestConfiguration?.ageRestrictedTreatment,
      AgeRestrictedTreatment.child,
    );
    expect(
      mobileAds.requestConfiguration?.maxAdContentRating,
      MaxAdContentRating.g,
    );
  });
}
