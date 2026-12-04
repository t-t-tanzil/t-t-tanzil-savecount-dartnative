import 'package:material_ui/material_ui.dart';
import 'package:savecount_core/savecount_core.dart';

import '../data/store.dart';
import '../ui/common.dart';

/// Add (selectedId == null) or edit a subscription.
class EditScreen extends StatefulWidget {
  const EditScreen({super.key});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  late final Subscription? _original = selectedId == null ? null : store.byId(selectedId!);

  late final _name = TextEditingController(text: _original?.name ?? '');
  late final _price = TextEditingController(
    text: _original == null ? '' : amountText(_original.priceMinor, _original.currency),
  );
  late final _notes = TextEditingController(text: _original?.notes ?? '');
  late String _currency = _original?.currency ?? store.defaultCurrency;
  late BillingCycle _cycle = _original?.cycle ?? BillingCycle.monthly;
  late Day _anchor = _original?.anchor ?? AppStore.today;
  late bool _trial = _original?.isTrial ?? false;
  late Day? _trialEnd = _original?.trialEnd;
  late Category _category = _original?.category ?? Category.streaming;
  late int _remindDays = _original?.remindDaysBefore ?? store.defaultRemindDays;
  bool _remind = true;
  bool _touched = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? get _nameError => _name.text.trim().isEmpty ? 'Enter a name' : null;
  String? get _priceError =>
      parseMoney(_price.text, _currency) == null ? 'Enter a price, like 12.99' : null;
  String? get _trialError => _trial && (_trialEnd == null || _trialEnd!.isBefore(AppStore.today))
      ? 'Pick a trial end date from today on'
      : null;
  bool get _valid => _nameError == null && _priceError == null && _trialError == null;

  Future<Day?> _pickDay(Day initial, {Day? first}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.toLocal(),
      firstDate: (first ?? Day(AppStore.today.year - 10, 1, 1)).toLocal(),
      lastDate: DateTime(AppStore.today.year + 10, 12, 31),
    );
    return picked == null ? null : Day.of(picked);
  }

  Future<void> _save() async {
    setState(() => _touched = true);
    if (!_valid) return;
    final s = Subscription(
      id: _original?.id ?? 'sub-${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      priceMinor: parseMoney(_price.text, _currency)!,
      currency: _currency,
      cycle: _cycle,
      anchor: _anchor,
      isTrial: _trial,
      trialEnd: _trial ? _trialEnd : null,
      category: _category,
      remindDaysBefore: _remindDays,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      canceled: _original?.canceled ?? false,
      createdAt: _original?.createdAt ?? DateTime.now(),
    );
    await store.save(s, remind: _remind);
    if (mounted) Navigator.pop(context);
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_original == null ? 'New subscription' : 'Edit'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _name,
              autofocus: _original == null,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'Netflix',
                errorText: _touched ? _nameError : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Price',
                      hintText: '12.99',
                      errorText: _touched ? _priceError : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _currency,
                  items: [
                    for (final c in supportedCurrencies) DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (c) => setState(() => _currency = c ?? _currency),
                ),
              ],
            ),
          ),
          _label('Billed every'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<BillingCycle>(
              segments: [
                for (final c in BillingCycle.values)
                  ButtonSegment(value: c, label: Text(c.label[0].toUpperCase() + c.label.substring(1))),
              ],
              selected: {_cycle},
              onSelectionChanged: (s) => setState(() => _cycle = s.first),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            title: const Text('First charge'),
            trailing: Text(_anchor.toString()),
            onTap: () async {
              final d = await _pickDay(_anchor);
              if (d != null) setState(() => _anchor = d);
            },
          ),
          ListTile(
            title: const Text('Free trial'),
            trailing: Switch(
              value: _trial,
              onChanged: (v) => setState(() {
                _trial = v;
                _trialEnd ??= AppStore.today.addDays(7);
              }),
            ),
          ),
          if (_trial)
            ListTile(
              title: const Text('Trial ends'),
              subtitle: _touched && _trialError != null ? Text(_trialError!) : null,
              trailing: Text(_trialEnd?.toString() ?? 'Pick a date'),
              onTap: () async {
                final d = await _pickDay(_trialEnd ?? AppStore.today, first: AppStore.today);
                if (d != null) setState(() => _trialEnd = d);
              },
            ),
          ListTile(
            title: const Text('Category'),
            trailing: DropdownButton<Category>(
              value: _category,
              items: [
                for (final c in Category.values) DropdownMenuItem(value: c, child: Text(c.label)),
              ],
              onChanged: (c) => setState(() => _category = c ?? _category),
            ),
          ),
          ListTile(
            title: const Text('Remind me'),
            trailing: Switch(value: _remind, onChanged: (v) => setState(() => _remind = v)),
          ),
          if (_remind)
            ListTile(
              title: const Text('When'),
              trailing: DropdownButton<int>(
                value: _remindDays,
                items: [
                  for (final d in Subscription.reminderChoices)
                    DropdownMenuItem(value: d, child: Text(reminderLabel(d))),
                ],
                onChanged: (d) => setState(() => _remindDays = d ?? _remindDays),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ),
        ],
      ),
    );
  }
}
