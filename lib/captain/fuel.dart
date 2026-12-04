import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'api.dart';
import 'capture.dart';
import 'i18n.dart';
import 'me.dart';
import 'theme.dart';
import 'trips.dart';

/// Litres, rate and amount read from a fuel receipt's text (on-phone OCR). Labels are looked for on each line
/// ("Volume 33.47", "Rate: 89.62", "Amount Rs 3000.00"); a missing value is worked out from the other two.
({double? litres, double? rate, double? amount}) pickFuel(String text) {
  final lines = text.toLowerCase().split('\n');
  final number = RegExp(r'\d+(?:[.,]\d{1,3})?');
  const rateWords = ['rate', 'price', 'rs/l', '/ltr', '/l'];
  double? find(List<String> labels, double min, double max, {List<String> skip = const []}) {
    for (var i = 0; i < lines.length; i++) {
      if (!labels.any(lines[i].contains) || skip.any(lines[i].contains)) continue;
      // the number is on the label's line, or on the next line on two-column receipts
      for (final line in [lines[i], if (i + 1 < lines.length) lines[i + 1]]) {
        for (final m in number.allMatches(line)) {
          final v = double.tryParse(m.group(0)!.replaceAll(',', '.'));
          if (v != null && v >= min && v <= max) return v;
        }
      }
    }
    return null;
  }

  var litres = find(['volume', 'vol', 'qty', 'quantity', 'litre', 'liter', 'ltr'], 1, 200, skip: rateWords); // not "Rate/Litre"
  var rate = find(rateWords, 30, 250);
  var amount = find(['amount', 'amt', 'total', 'sale', 'value'], 30, 50000, skip: rateWords);
  double r2(double v) => (v * 100).roundToDouble() / 100;
  if (amount == null && litres != null && rate != null) amount = r2(litres * rate);
  if (litres == null && amount != null && rate != null) litres = r2(amount / rate);
  if (rate == null && amount != null && litres != null && litres > 0) {
    final r = r2(amount / litres);
    if (r >= 30 && r <= 250) rate = r;
  }
  return (litres: litres, rate: rate, amount: amount);
}

/// Menu → Fuel log: this month's totals, past fill-ups, and "Add fuel" from a receipt photo.
class FuelScreen extends StatelessWidget {
  const FuelScreen({super.key, required this.api, required this.capture, required this.onLoggedOut});
  final Api api;
  final Capture capture;
  final VoidCallback onLoggedOut;

  Future<void> _add(BuildContext context, VoidCallback reload) async {
    final photo = await capture.photo(context, selfie: false, hintKey: 'hint_receipt');
    if (photo == null || !context.mounted) return;
    final text = await capture.readText(photo).catchError((_) => '');
    final read = pickFuel(text);
    if (!context.mounted) return;
    String fmt(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString());
    final c = {
      'litres': TextEditingController(text: fmt(read.litres)),
      'rate': TextEditingController(text: fmt(read.rate)),
      'amount': TextEditingController(text: fmt(read.amount)),
      'odometer': TextEditingController(),
    };
    var full = true; // fill to fill mileage needs full tanks; part fills count into the next one
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(builder: (d, setD) => AlertDialog(
        title: Text(d.t('fuel_confirm')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (read.amount == null) Text(d.t('fuel_not_read'), style: const TextStyle(color: C.muted)),
            for (final k in c.keys)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextField(
                  key: Key('fuel_$k'),
                  controller: c[k],
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: InputDecoration(labelText: d.t('fuel_$k')),
                ),
              ),
            SwitchListTile(
              key: const Key('fuel_full'),
              contentPadding: EdgeInsets.zero,
              title: Text(d.t('fuel_full_tank')),
              value: full,
              onChanged: (v) => setD(() => full = v),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(d.t('cancel'))),
          FilledButton(
            key: const Key('fuel_save'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(d, true),
            child: Text(d.t('save')),
          ),
        ],
      )),
    );
    if (ok != true || !context.mounted) return;
    final v = {for (final e in c.entries) e.key: double.tryParse(e.value.text.trim())};
    if (v['litres'] == null || v['rate'] == null || v['amount'] == null) return showMessage(context, context.t('err_INVALID_INPUT'));
    if (full && v['odometer'] == null) return showMessage(context, context.t('fuel_need_odo'));
    final typed = fmt(read.litres) != c['litres']!.text || fmt(read.rate) != c['rate']!.text || fmt(read.amount) != c['amount']!.text;
    try {
      final r = await api.addFuel(photo, v['litres']!, v['rate']!, v['amount']!, v['odometer']?.round(), typed: typed, ocrText: text, fullTank: full);
      if (context.mounted) {
        showMessage(context, r.flag != null ? context.t('fuel_flagged')
            : r.kmpl != null ? context.t('fuel_kmpl', {'v': '${r.kmpl}'}) : context.t('saved'));
      }
      reload();
    } on ApiException catch (e) {
      if (e.loggedOut) return onLoggedOut();
      if (context.mounted) showMessage(context, errorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final money = NumberFormat.decimalPattern('en_IN');
    return Scaffold(
      appBar: AppBar(title: Text(context.t('fuel_log'))),
      body: Loaded<Map<String, dynamic>>(
        load: api.fuel,
        onLoggedOut: onLoggedOut,
        builder: (context, f, reload) {
          final m = f['month'] as Map;
          return [
            CardBox(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.t('fuel_this_month'), style: tt.labelMedium?.copyWith(color: C.muted, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('₹${money.format(m['amount'])}', key: const Key('fuel_month_amount'), style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                Text(context.t('fuel_month_sub', {'l': '${m['litres']}', 'n': '${m['count']}'}), style: tt.bodyMedium?.copyWith(color: C.muted)),
              ]),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('fuel_add'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: C.cyan, foregroundColor: C.ink),
              onPressed: () => _add(context, reload),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(context.t('fuel_add')),
            ),
            const SizedBox(height: 12),
            for (final e in (f['entries'] as List).cast<Map>())
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CardBox(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${e['litres']} L · ₹${e['rate']}/L', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Text('${DateFormat('d MMM').format(DateTime.parse('${e['day']}'))} · ${e['car']}', style: tt.bodyMedium?.copyWith(color: C.muted)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('₹${money.format(e['amount'])}', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      if (e['flag'] != null) Text(context.t('fuel_checking'), style: const TextStyle(color: Color(0xFF8A5300), fontSize: 12, fontWeight: FontWeight.w700)),
                    ]),
                  ]),
                ),
              ),
          ];
        },
      ),
    );
  }
}
