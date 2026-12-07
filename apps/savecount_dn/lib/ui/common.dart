import 'package:dartnative/dartnative.dart';
import 'package:savecount_core/savecount_core.dart';

import '../data/store.dart';

/// Set in main(). The one store every screen watches.
late final AppStore store;

/// Which subscription the detail and edit screens show. Kept outside the
/// route so a hot restart, which replays routes by name, finds it again.
String? selectedId;

IconData categoryIcon(Category c) => switch (c) {
      Category.streaming => CupertinoIcons.tv,
      Category.music => CupertinoIcons.music_note,
      Category.cloud => CupertinoIcons.cloud,
      Category.software => CupertinoIcons.device_laptop,
      Category.fitness => CupertinoIcons.heart,
      Category.news => CupertinoIcons.news,
      Category.other => CupertinoIcons.square_grid_2x2,
    };

const trialColor = Color(0xFFF57C00);

String priceLabel(Subscription s) => '${formatMoney(s.priceMinor, s.currency)} / ${s.cycle.short}';

/// What a row says about the next charge.
String nextLabel(Subscription s, Day today) {
  final next = nextCharge(s, today);
  if (next == null) return 'Canceled';
  final what = s.isTrial && s.trialEnd == next ? 'Trial ends' : 'Renews';
  return '$what ${relativeDay(today, next)}';
}

String reminderLabel(int days) => switch (days) {
      0 => 'On the day',
      1 => '1 day before',
      _ => '$days days before',
    };

/// The small orange TRIAL tag.
class TrialBadge extends StatelessWidget {
  const TrialBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: trialColor,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'TRIAL',
          style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 11, fontWeight: FontWeight.w700),
        ),
      );
}

/// One subscription in a list.
class SubscriptionRow extends StatelessWidget {
  const SubscriptionRow({super.key, required this.sub, required this.today, this.onTap});

  final Subscription sub;
  final Day today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dim = sub.canceled;
    final secondary = MediaQuery.of(context).platformBrightness == Brightness.dark
        ? const Color(0xFF9E9E9E)
        : const Color(0xFF757575);
    return Semantics(
      label: '${sub.name}, ${priceLabel(sub)}, ${nextLabel(sub, today)}',
      button: true,
      excludeSemantics: true,
      child: ListTile(
        onTap: onTap,
        leading: Icon(categoryIcon(sub.category)),
        title: Row(
          children: [
            Flexible(
              child: Text(
                sub.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  decoration: dim ? TextDecoration.lineThrough : null,
                  color: dim ? secondary : null,
                ),
              ),
            ),
            if (sub.isTrial && !dim) ...[const SizedBox(width: 8), const TrialBadge()],
          ],
        ),
        subtitle: Text(nextLabel(sub, today)),
        trailing: Text(
          priceLabel(sub),
          style: TextStyle(fontWeight: FontWeight.w600, color: dim ? secondary : null),
        ),
      ),
    );
  }
}
