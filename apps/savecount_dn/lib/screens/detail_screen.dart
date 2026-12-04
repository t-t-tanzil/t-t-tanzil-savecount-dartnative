import 'package:dartnative/dartnative.dart';
import 'package:dn_calendar/dn_calendar.dart';
import 'package:savecount_core/savecount_core.dart';

import '../data/store.dart';
import '../ui/common.dart';
import 'upcoming_screen.dart' show shortDate;

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool? _reminderOn;

  @override
  void initState() {
    super.initState();
    final s = _sub;
    if (s != null) {
      store.reminderScheduled(s).then((on) {
        if (mounted) setState(() => _reminderOn = on);
      });
    }
  }

  Subscription? get _sub => selectedId == null ? null : store.byId(selectedId!);

  void _toast(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _addToCalendar(Subscription s) async {
    final next = nextCharge(s, AppStore.today);
    if (next == null) return;
    final trialEnding = s.isTrial && s.trialEnd == next;
    final day = next.toLocal();
    final result = await DnCalendar.addEvent(CalendarEvent(
      title: trialEnding ? '${s.name} trial ends' : '${s.name} renews',
      start: day,
      end: day,
      allDay: true,
      notes: '${priceLabel(s)} · Savecount',
      recurrence: trialEnding
          ? CalendarRecurrence.none
          : switch (s.cycle) {
              BillingCycle.weekly => CalendarRecurrence.weekly,
              BillingCycle.monthly => CalendarRecurrence.monthly,
              // No quarterly rule in the plugin's v0.1: the first charge only.
              BillingCycle.quarterly => CalendarRecurrence.none,
              BillingCycle.yearly => CalendarRecurrence.yearly,
            },
      alerts: s.remindDaysBefore == 0 ? const [] : [Duration(days: s.remindDaysBefore)],
    ));
    if (!mounted) return;
    switch (result.status) {
      case AddEventStatus.saved:
        _toast('Added to your calendar');
      case AddEventStatus.launched:
        _toast('Opened in your calendar app');
      case AddEventStatus.unavailable:
        _toast('No calendar available on this phone');
      case AddEventStatus.busy:
      case AddEventStatus.canceled:
        break;
    }
  }

  Future<void> _toggleReminder(Subscription s, bool on) async {
    setState(() => _reminderOn = on);
    final ok = await store.setReminder(s, on);
    if (!ok && mounted) {
      setState(() => _reminderOn = false);
      _toast('Notifications are off for Savecount in Settings');
    }
  }

  Future<void> _delete(Subscription s) async {
    final choice = await showAlert(
      context: context,
      title: 'Delete ${s.name}?',
      message: 'Its reminder is removed too.',
      actions: const ['Cancel', 'Delete'],
    );
    if (choice != 1) return;
    await store.delete(s);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    store.watch(context);
    final s = _sub;
    if (s == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Not found')));
    }
    final today = AppStore.today;
    final next = nextCharges(s, today, 3);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/edit'),
            child: const Text('Edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(formatMoney(s.priceMinor, s.currency),
                      style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
                  Text(' / ${s.cycle.label}', style: const TextStyle(fontSize: 17)),
                  if (s.isTrial) ...[const SizedBox(width: 10), const TrialBadge()],
                ]),
                const SizedBox(height: 4),
                Text(nextLabel(s, today)),
                if (s.cycle != BillingCycle.monthly)
                  Text('${formatMoney(monthlyMinor(s), s.currency)} per month on average'),
              ],
            ),
          ),
          if (next.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text('Next charges', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            for (final d in next)
              ListTile(
                title: Text('${shortDate(d)}, ${d.year}'),
                trailing: Text(relativeDay(today, d)),
              ),
          ],
          const Divider(),
          if (!s.canceled) ...[
            ListTile(
              title: const Text('Remind me'),
              subtitle: Text('${reminderLabel(s.remindDaysBefore)}, at 9:00'),
              trailing: Switch(
                value: _reminderOn ?? false,
                onChanged: _reminderOn == null ? null : (on) => _toggleReminder(s, on),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: FilledButton(
                onPressed: () => _addToCalendar(s),
                child: const Text('Add to Calendar'),
              ),
            ),
          ],
          if (s.notes != null && s.notes!.isNotEmpty)
            ListTile(title: const Text('Notes'), subtitle: Text(s.notes!)),
          ListTile(title: const Text('Category'), trailing: Text(s.category.label)),
          ListTile(title: const Text('First charge'), trailing: Text(s.anchor.toString())),
          const Divider(),
          ListTile(
            title: Text(s.canceled ? 'Reactivate' : 'Mark as canceled'),
            onTap: () => store.setCanceled(s, !s.canceled),
          ),
          ListTile(
            title: const Text('Delete', style: TextStyle(color: Color(0xFFD32F2F))),
            onTap: () => _delete(s),
          ),
        ],
      ),
    );
  }
}
