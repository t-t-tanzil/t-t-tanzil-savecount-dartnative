/// How often a subscription bills.
enum BillingCycle {
  weekly('week', 'wk'),
  monthly('month', 'mo'),
  quarterly('quarter', 'qtr'),
  yearly('year', 'yr');

  const BillingCycle(this.label, this.short);
  final String label;
  final String short;
}

enum Category {
  streaming('Streaming'),
  music('Music'),
  cloud('Cloud'),
  software('Software'),
  fitness('Fitness'),
  news('News'),
  other('Other');

  const Category(this.label);
  final String label;
}

/// A date with no time and no zone: a billing day.
final class Day implements Comparable<Day> {
  const Day(this.year, this.month, this.day);

  factory Day.of(DateTime d) => Day(d.year, d.month, d.day);

  /// Parses `yyyy-mm-dd`.
  factory Day.parse(String s) {
    final p = s.split('-').map(int.parse).toList();
    return Day(p[0], p[1], p[2]);
  }

  final int year;
  final int month;
  final int day;

  /// Midnight UTC, used only for arithmetic.
  DateTime get _utc => DateTime.utc(year, month, day);

  /// Local midnight of this day.
  DateTime toLocal() => DateTime(year, month, day);

  Day addDays(int n) => Day.of(_utc.add(Duration(days: n)));

  int daysUntil(Day other) => other._utc.difference(_utc).inDays;

  bool isBefore(Day other) => compareTo(other) < 0;
  bool isAfter(Day other) => compareTo(other) > 0;

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) =>
      other is Day && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

final class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.priceMinor,
    required this.currency,
    required this.cycle,
    required this.anchor,
    this.isTrial = false,
    this.trialEnd,
    this.category = Category.other,
    this.remindDaysBefore = 1,
    this.notes,
    this.canceled = false,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Price in minor units (cents), so totals never drift.
  final int priceMinor;

  /// ISO 4217 code, e.g. `EUR`.
  final String currency;
  final BillingCycle cycle;

  /// The first billing day; renewals repeat from it.
  final Day anchor;
  final bool isTrial;

  /// When a trial turns into a paid subscription.
  final Day? trialEnd;
  final Category category;

  /// 0, 1, 3 or 7.
  final int remindDaysBefore;
  final String? notes;
  final bool canceled;
  final DateTime createdAt;

  static const reminderChoices = [0, 1, 3, 7];

  Subscription copyWith({
    String? name,
    int? priceMinor,
    String? currency,
    BillingCycle? cycle,
    Day? anchor,
    bool? isTrial,
    Day? Function()? trialEnd,
    Category? category,
    int? remindDaysBefore,
    String? Function()? notes,
    bool? canceled,
  }) =>
      Subscription(
        id: id,
        name: name ?? this.name,
        priceMinor: priceMinor ?? this.priceMinor,
        currency: currency ?? this.currency,
        cycle: cycle ?? this.cycle,
        anchor: anchor ?? this.anchor,
        isTrial: isTrial ?? this.isTrial,
        trialEnd: trialEnd == null ? this.trialEnd : trialEnd(),
        category: category ?? this.category,
        remindDaysBefore: remindDaysBefore ?? this.remindDaysBefore,
        notes: notes == null ? this.notes : notes(),
        canceled: canceled ?? this.canceled,
        createdAt: createdAt,
      );

  /// A flat map for SQLite. Both apps store exactly this.
  Map<String, Object?> toRow() => {
        'id': id,
        'name': name,
        'price_minor': priceMinor,
        'currency': currency,
        'cycle': cycle.name,
        'anchor': anchor.toString(),
        'is_trial': isTrial ? 1 : 0,
        'trial_end': trialEnd?.toString(),
        'category': category.name,
        'remind_days': remindDaysBefore,
        'notes': notes,
        'canceled': canceled ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Subscription.fromRow(Map<String, Object?> r) => Subscription(
        id: r['id'] as String,
        name: r['name'] as String,
        priceMinor: r['price_minor'] as int,
        currency: r['currency'] as String,
        cycle: BillingCycle.values.byName(r['cycle'] as String),
        anchor: Day.parse(r['anchor'] as String),
        isTrial: (r['is_trial'] as int) == 1,
        trialEnd: r['trial_end'] == null ? null : Day.parse(r['trial_end'] as String),
        category: Category.values.byName(r['category'] as String),
        remindDaysBefore: r['remind_days'] as int,
        notes: r['notes'] as String?,
        canceled: (r['canceled'] as int) == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
      );

  /// The one table both apps create.
  static const createTableSql = '''
CREATE TABLE IF NOT EXISTS subscriptions (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  price_minor INTEGER NOT NULL,
  currency TEXT NOT NULL,
  cycle TEXT NOT NULL,
  anchor TEXT NOT NULL,
  is_trial INTEGER NOT NULL DEFAULT 0,
  trial_end TEXT,
  category TEXT NOT NULL,
  remind_days INTEGER NOT NULL DEFAULT 1,
  notes TEXT,
  canceled INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
)''';
}
