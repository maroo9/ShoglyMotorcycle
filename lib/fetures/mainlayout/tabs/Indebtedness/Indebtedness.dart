import 'package:flutter/material.dart';
import 'package:shoghly/Core/ColorsManger/Colorsmanger.dart';
import 'package:shoghly/Models/DebtModel.dart';
import 'package:shoghly/Models/representativeModel.dart';
import 'package:shoghly/Services/FirebaseServices.dart';

import '../../../../l10n/app_localizations.dart';

class Indebtedness extends StatelessWidget {
   Indebtedness({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colorsmanger.bg,
        appBar: AppBar(
          title:Text(AppLocalizations.of(context)!.indebtedness),
          backgroundColor: Colorsmanger.darkblue,
          foregroundColor: Colors.white,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    floatingActionButton: Padding(
      padding: const EdgeInsets.only(bottom: 50),
      child: FloatingActionButton.extended(
        backgroundColor: Colorsmanger.darkblue,
        foregroundColor: Colors.white,
        onPressed: () => _showAddDebt(context),
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context)!.new_debt),
      ),
    ),
        body: StreamBuilder<List<DebtModel>>(
          stream: FirebaseServices.streamDebts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) return const Center(child: Text('Could not load debts.'));
            final debts = snapshot.data ?? [];
            final outstanding = debts.fold<double>(0, (sum, debt) => sum + debt.remainingAmount);
            return Column(children: [
              Container(
                margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: Colorsmanger.darkblue, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.account_balance_wallet, color: Colors.white, size: 32),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                     Text(AppLocalizations.of(context)!.total_outstanding, style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 5),
                    Text('${outstanding.toStringAsFixed(2)} EGP', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 23)),
                  ])),
                  Text('${debts.where((debt) => !debt.isPaid).length} open', style: const TextStyle(color: Colors.white70)),
                ]),
              ),
              Expanded(child: debts.isEmpty
                  ?  Center(child: Text(AppLocalizations.of(context)!.no_debts_recorded))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      itemCount: debts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _DebtCard(debt: debts[index]),
                    )),
            ]);
          },
        ),
      );

  Future<void> _showAddDebt(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context, isScrollControlled: true, useSafeArea: true,
      builder: (_) => const _AddDebtSheet(),
    );
  }
}

class _AddDebtSheet extends StatefulWidget {
  const _AddDebtSheet();

  @override
  State<_AddDebtSheet> createState() => _AddDebtSheetState();
}

class _AddDebtSheetState extends State<_AddDebtSheet> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _representativeId;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
           Text(AppLocalizations.of(context)!.record_a_debt, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          StreamBuilder<List<RepresentativeModel>>(
            stream: FirebaseServices.streamRepresentatives(),
            builder: (context, snapshot) {
              final reps = snapshot.data ?? [];
              return DropdownButtonFormField<String>(
                value: _representativeId,
                decoration:  InputDecoration(labelText:AppLocalizations.of(context)!.representative_optional, border: OutlineInputBorder()),
                items: reps.map((rep) => DropdownMenuItem(value: rep.id, child: Text(rep.name))).toList(),
                onChanged: (value) => setState(() {
                  _representativeId = value;
                  for (final rep in reps) {
                    if (rep.id == value) _name.text = rep.name;
                  }
                }),
              );
            },
          ),
          const SizedBox(height: 10),
          TextField(controller: _name, decoration:  InputDecoration(labelText:AppLocalizations.of(context)!.person_name , border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (EGP)', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _note, decoration:  InputDecoration(labelText: AppLocalizations.of(context)!.details, border: OutlineInputBorder())),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save debt')),
        ])),
      );

  Future<void> _save() async {
    final value = double.tryParse(_amount.text.trim());
    if (_name.text.trim().isEmpty || value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a name and a valid amount.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseServices.saveDebt(DebtModel(
        id: FirebaseServicesDebtRef.create(),
        personName: _name.text.trim(),
        representativeId: _representativeId,
        originalAmount: value,
        date: DateTime.now(),
        note: _note.text.trim(),
      ));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save debt.')));
      }
    }
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.debt});
  final DebtModel debt;

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(backgroundColor: debt.isPaid ? Colors.green.shade50 : Colors.orange.shade50, child: Icon(debt.isPaid ? Icons.check : Icons.person, color: debt.isPaid ? Colors.green : Colors.deepOrange)),
          title: Text(debt.personName, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${debt.isPaid ? 'Paid in full' : 'Remaining ${debt.remainingAmount.toStringAsFixed(2)} EGP'}\nOriginal ${debt.originalAmount.toStringAsFixed(2)} EGP · Repaid ${debt.repaidAmount.toStringAsFixed(2)} EGP'),
          isThreeLine: true,
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _DebtDetails(debtId: debt.id))),
        ),
      );
}

class _DebtDetails extends StatelessWidget {
  const _DebtDetails({required this.debtId});
  final String debtId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colorsmanger.bg,
    appBar: AppBar(title:  Text(AppLocalizations.of(context)!.debt_details), backgroundColor: Colorsmanger.darkblue, foregroundColor: Colors.white),
    body: StreamBuilder<List<DebtModel>>(
      stream: FirebaseServices.streamDebts(),
      builder: (context, snapshot) {
        final matches = (snapshot.data ?? []).where((debt) => debt.id == debtId);
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return const Center(child: Text('Could not load debt details.'));
        if (matches.isEmpty) return const Center(child: Text('This debt was not found.'));
        final debt = matches.first;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(debt.personName, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            if (debt.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(debt.note)),
            const Divider(height: 24),
            _amountRow(AppLocalizations.of(context)!.original_amount, debt.originalAmount),
            _amountRow(AppLocalizations.of(context)!.repaid_amount, debt.repaidAmount),
            _amountRow(AppLocalizations.of(context)!.remaining, debt.remainingAmount, bold: true),
          ]))),
          const SizedBox(height: 18),
          Row(children: [ Expanded(child: Text(AppLocalizations.of(context)!.repayment_history, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), if (!debt.isPaid) FilledButton.icon(onPressed: () => _showRepayment(context, debt), icon: const Icon(Icons.add), label:  Text(AppLocalizations.of(context)!.add_payment))]),
          const SizedBox(height: 8),
          if (debt.repayments.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('No repayments recorded yet.'))
          else ...debt.repayments.reversed.map((repayment) => Card(child: ListTile(leading: const Icon(Icons.call_received, color: Colors.green), title: Text('+ ${repayment.amount.toStringAsFixed(2)} EGP'), subtitle: Text('${repayment.date.toLocal().toString().split('.').first}${repayment.note.isEmpty ? '' : '\n${repayment.note}'}')))),
        ]);
      },
    ),
  );

  Widget _amountRow(String label, double amount, {bool bold = false}) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal))), Text('${amount.toStringAsFixed(2)} EGP', style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal))]));

  Future<void> _showRepayment(BuildContext context, DebtModel debt) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _RepaymentDialog(debt: debt),
    );
  }
}

class _RepaymentDialog extends StatefulWidget {
  const _RepaymentDialog({required this.debt});
  final DebtModel debt;

  @override
  State<_RepaymentDialog> createState() => _RepaymentDialogState();
}

class _RepaymentDialogState extends State<_RepaymentDialog> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('Payment from ${widget.debt.personName}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${AppLocalizations.of(context)!.remaining}: ${widget.debt.remainingAmount.toStringAsFixed(2)} EGP',),
          TextField(controller: _amount, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount received (EGP)')),
          TextField(controller: _note, decoration: const InputDecoration(labelText: 'Note (optional)')),
        ]),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save payment')),
        ],
      );

  Future<void> _save() async {
    final value = double.tryParse(_amount.text.trim());
    if (value == null || value <= 0 || value > widget.debt.remainingAmount + 0.001) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter an amount up to the remaining balance.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseServices.addDebtRepayment(widget.debt.id, DebtRepayment(
        id: FirebaseServicesDebtRef.create(),
        amount: value,
        date: DateTime.now(),
        note: _note.text.trim(),
      ));
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not record repayment.')));
      }
    }
  }
}

class FirebaseServicesDebtRef {
  static String create() => DateTime.now().microsecondsSinceEpoch.toString();
}
