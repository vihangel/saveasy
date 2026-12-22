import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
// Os codecs nativos do plugin são necessários para simular as respostas dos dois canais.
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ad_instance_manager.dart' show instanceManager;
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ump/user_messaging_codec.dart';
import 'package:saveeasy2026/shared/data/models/models.dart';
import 'package:saveeasy2026/shared/services/admob.dart';
import 'package:saveeasy2026/shared/widgets/widgets.dart';

void main() {
  testWidgets('iOS bloqueia a cobrança e exibe apenas o cálculo local', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Text('Início'))));
      final context = tester.element(find.text('Início'));
      expect(await showCheckout(context, PaymentIntent.donation(postId: '123', amount: 10)), isNull);
      final closed = showPaymentPreview(context, 'Doação', 10, 'Não haverá transferência.');
      await tester.pumpAndSettle();
      expect(find.textContaining('Simulação sem cobrança'), findsOneWidget);
      expect(find.textContaining('Pix'), findsNothing);
      await tester.tap(find.text('Fechar simulação'));
      await tester.pumpAndSettle();
      await closed;
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Recusar rastreamento não ativa o AdMob', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    const channel = MethodChannel('br.com.saveeasy.app/tracking');
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return false;
    });
    try {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await AdMob.initialize();
      expect(calls, ['authorize']);
      expect(AdMob.enabled.value, isFalse);
    } finally {
      messenger.setMockMethodCallHandler(channel, null);
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('iOS só inicializa o AdMob após ATT e UMP, e remove o banner ao revogar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    const tracking = MethodChannel('br.com.saveeasy.app/tracking');
    final consent = MethodChannel(
      'plugins.flutter.io/google_mobile_ads/ump',
      StandardMethodCodec(UserMessagingCodec()),
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <String>[];
    var authorized = true;
    var allowed = false;
    messenger.setMockMethodCallHandler(tracking, (call) async {
      calls.add(call.method);
      return authorized;
    });
    messenger.setMockMethodCallHandler(consent, (call) async {
      calls.add(call.method);
      if (call.method.endsWith('#canRequestAds')) return allowed;
      if (call.method.endsWith('#getPrivacyOptionsRequirementStatus')) return 1;
      return null;
    });
    messenger.setMockMethodCallHandler(instanceManager.channel, (call) async {
      calls.add(call.method);
      if (call.method == 'MobileAds#initialize') return InitializationStatus({});
      return null;
    });
    try {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await AdMob.initialize();
      expect(AdMob.enabled.value, isFalse);
      expect(calls.first, 'authorize');
      expect(calls.last, 'ConsentInformation#canRequestAds');
      expect(calls, isNot(contains('MobileAds#initialize')));
      allowed = true;
      await Future.wait([AdMob.initialize(), AdMob.initialize()]);
      expect(AdMob.enabled.value, isTrue);
      expect(calls.where((m) => m == 'MobileAds#initialize'), hasLength(1));
      authorized = false;
      await AdMob.initialize();
      expect(AdMob.enabled.value, isFalse);
    } finally {
      for (final channel in [tracking, consent, instanceManager.channel]) {
        messenger.setMockMethodCallHandler(channel, null);
      }
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
