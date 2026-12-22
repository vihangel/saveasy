import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../utils/formatters.dart';
import 'adaptive_sheet.dart';

/// A simulação iOS é apenas um cálculo local. Não cria uma cobrança ou
/// confirma uma operação no sandbox compartilhado pelos outros clientes.
bool get previewPayments => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

Future<void> showPaymentPreview(BuildContext context, String title, double total, String explanation) async {
  await showAdaptiveSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(Formatters.currency(total), style: Theme.of(sheet).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text('Simulação sem cobrança. $explanation'),
            const SizedBox(height: 20),
            FilledButton(onPressed: () => Navigator.pop(sheet), child: const Text('Fechar simulação')),
          ],
        ),
      ),
    ),
  );
}
