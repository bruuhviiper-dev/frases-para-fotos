import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' hide AppState;
import 'package:provider/provider.dart';

import '../services/ads_service.dart';
import '../services/app_state.dart';

class NativeAdInline extends StatefulWidget {
  const NativeAdInline({super.key});

  @override
  State<NativeAdInline> createState() => _NativeAdInlineState();
}

class _NativeAdInlineState extends State<NativeAdInline> {
  NativeAd? _ad;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.read<AppState>().adsRemoved) return;
    if (_ad != null) return;
    _ad = NativeAd(
      adUnitId: AdsService.instance.nativeUnitId,
      listener: NativeAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (_, __) => setState(() => _loaded = false),
      ),
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.medium,
        mainBackgroundColor: Colors.transparent,
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 320, maxHeight: 400),
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}

class NativeAdSmall extends StatefulWidget {
  const NativeAdSmall({super.key});

  @override
  State<NativeAdSmall> createState() => _NativeAdSmallState();
}

class _NativeAdSmallState extends State<NativeAdSmall> {
  NativeAd? _ad;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.read<AppState>().adsRemoved) return;
    if (_ad != null) return;
    _ad = NativeAd(
      adUnitId: AdsService.instance.nativeUnitId,
      listener: NativeAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (_, __) => setState(() => _loaded = false),
      ),
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: Colors.transparent,
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 90, maxHeight: 120),
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}

