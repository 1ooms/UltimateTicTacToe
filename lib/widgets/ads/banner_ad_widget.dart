import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:ultimate_tic_tac_toe/controllers/ad_controller.dart';
import 'package:ultimate_tic_tac_toe/controllers/consent_controller.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key, this.adSize = AdSize.banner});

  final AdSize adSize;

  String get adUnitId {
    if (kDebugMode) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? 'ca-app-pub-3940256099942544/2934735716' // iOS Test Banner
          : 'ca-app-pub-3940256099942544/6300978111'; // Android Test Banner
    }
    return 'ca-app-pub-2203878385400561/2767919472'; // Production Banner
  }

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  final adController = AdController();
  final consentController = ConsentController.instance;

  late final Listenable _adConditions = Listenable.merge([
    adController.adSettingNotifier,
    consentController.canRequestAds,
  ]);

  bool get _showAds =>
      adController.adSettingNotifier.value &&
      consentController.canRequestAds.value;

  @override
  void initState() {
    super.initState();
    _adConditions.addListener(_adConditionsChanged);
    if (_showAds) {
      _loadAd();
    }
  }

  @override
  void dispose() {
    _adConditions.removeListener(_adConditionsChanged);
    _bannerAd?.dispose();
    super.dispose();
  }

  void _adConditionsChanged() {
    if (_showAds && _bannerAd == null) {
      _loadAd();
    }
  }

  void _loadAd() {
    final bannerAd = BannerAd(
      size: widget.adSize,
      adUnitId: widget.adUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() {
            _bannerAd = ad as BannerAd;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('BannerAd failed to load: $error');
          ad.dispose();
        },
      ),
    );

    // Start loading.
    bannerAd.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _adConditions,
      builder: (context, child) {
        return SafeArea(
          child: SizedBox(
            width: widget.adSize.width.toDouble(),
            height: widget.adSize.height.toDouble(),
            child: (_showAds && _bannerAd != null)
                ? AdWidget(ad: _bannerAd!)
                : const SizedBox(),
          ),
        );
      },
    );
  }
}
