import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme.dart';
import '../../shared/data/models/models.dart';
import '../../shared/data/repositories/repositories.dart';
import '../../shared/utils/context_x.dart';
import '../../shared/utils/formatters.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/utils/validators.dart';

/// Painel financeiro: doações recebidas, inscrições, vendas e repasses.
class FinancePage extends StatefulWidget {
  const FinancePage({super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  late Future<FinanceSummary> _summary = context.read<WalletRepository>().finance();

  Future<void> _payout(FinanceSummary summary) async {
    final amount = TextEditingController(text: summary.available.toStringAsFixed(2).replaceAll('.', ','));
    final pix = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final value = Validators.parseMoney(amount.text) ?? 0;
          final amountError = amount.text.isEmpty || value > 0
              ? (value > summary.available ? 'Acima do disponível' : null)
              : 'Valor inválido';
          final valid = value > 0 && amountError == null && pix.text.trim().length >= 5;
          return AlertDialog(
            title: const Text('Pedir repasse'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
                  onChanged: (_) => setDialogState(() {}),
                  decoration: InputDecoration(
                    labelText: r'Valor (R$)',
                    helperText: 'Disponível: ${Formatters.currency(summary.available)}',
                    errorText: amountError,
                  ),
                ),
                TextField(
                  controller: pix,
                  autocorrect: false,
                  onChanged: (_) => setDialogState(() {}),
                  decoration: const InputDecoration(labelText: 'Chave Pix'),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
              FilledButton(onPressed: valid ? () => Navigator.pop(context, true) : null, child: const Text('Pedir')),
            ],
          );
        },
      ),
    );
    if (!(ok ?? false) || !mounted) return;
    try {
      final updated = context.read<WalletRepository>().requestPayout(
        amount: Validators.parseMoney(amount.text) ?? 0,
        pixKey: pix.text.trim(),
      );
      await updated;
      if (!mounted) return;
      setState(() => _summary = updated);
      context.showMessage('Repasse solicitado. O pagamento é feito em até 2 dias úteis.');
    } on AppException catch (e) {
      if (mounted) context.showMessage(e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Painel financeiro')),
      body: FutureBuilder<FinanceSummary>(
        future: _summary,
        builder: (context, snapshot) {
          if (snapshot.hasError) return EmptyState(message: snapshot.error.toString(), icon: Icons.cloud_off);
          final s = snapshot.data;
          if (s == null) return const Center(child: CircularProgressIndicator());
          return ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      previewPayments ? 'Saldo simulado' : 'Disponível para repasse',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      Formatters.currency(s.available),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                    ),
                    if (s.feePercent > 0)
                      Text(
                        'Já descontada a taxa da plataforma (${s.feePercent.toStringAsFixed(1)}%)',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    const SizedBox(height: 12),
                    if (!previewPayments)
                      FilledButton.tonal(
                        onPressed: s.available >= 10 ? () => _payout(s) : null,
                        child: const Text('Pedir repasse via Pix'),
                      ),
                    // Explica o botão desativado (antes não dizia o motivo).
                    if (!previewPayments && s.available < 10)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'O repasse fica disponível a partir de R\$ 10,00 de saldo.',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              const VerificationBanner(
                margin: EdgeInsets.only(top: 16),
                message: 'Os repasses via Pix são liberados para contas verificadas.',
              ),
              const SizedBox(height: 16),
              _Line(
                icon: Icons.volunteer_activism_rounded,
                label: 'Doações em dinheiro',
                value: Formatters.currency(s.donations),
              ),
              _Line(
                icon: Icons.monetization_on_rounded,
                label: 'Doações com moedas (fundo)',
                value: Formatters.currency(s.donationsFromCoins),
              ),
              _Line(icon: Icons.numbers_rounded, label: 'Número de doações', value: '${s.donationsCount}'),
              _Line(
                icon: Icons.groups_rounded,
                label: 'Inscrições (${s.activeSubscribers} ativas)',
                value: Formatters.currency(s.subscriptions),
              ),
              _Line(
                icon: Icons.storefront_rounded,
                label: 'Vendas (${s.salesCount})',
                value: Formatters.currency(s.sales),
              ),
              if (s.ordersToShip > 0)
                _Line(icon: Icons.local_shipping_rounded, label: 'Pedidos para enviar', value: '${s.ordersToShip}'),
              _Line(icon: Icons.outbox_rounded, label: 'Repasses pedidos/pagos', value: Formatters.currency(s.payouts)),
              if (s.payoutHistory.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Repasses', style: Theme.of(context).textTheme.titleMedium),
                for (final p in s.payoutHistory)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(Formatters.currency(p.amount)),
                    subtitle: Text(Formatters.date(p.createdAt.toLocal())),
                    trailing: Text(switch (p.status) {
                      'paid' => 'Pago',
                      'rejected' => 'Recusado',
                      _ => 'Em análise',
                    }),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.orange),
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
