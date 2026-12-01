import 'package:bkdash_core/bkdash_core.dart';
import 'package:bkdash_money/bkdash_money.dart';

import '../l10n/app_localizations.dart';
import 'date_formatter.dart';
import 'factory_zone.dart';
import 'money_formatter.dart';
import 'numeral_system.dart';

/// The one object a screen formats everything with.
///
/// Money, quantities, rates, dates and relative times all come from here, so a
/// screen cannot format an amount with one set of separators and a date with
/// another, and cannot forget the factory time zone: [dateTime] takes the
/// instant the server sent and converts it itself.
///
/// It is a facade over [MoneyFormatter] and [DateFormatter], not a third
/// implementation — the two stay separate because their rules are separate, and
/// this class is what a feature should depend on.
final class AppFormatter {
  AppFormatter({
    required this.scale,
    required this.zone,
    this.numerals = NumeralSystem.western,
    this.isolateNumbers = true,
    this.groupingSeparator = ',',
    this.decimalSeparator = '.',
    this.dateSeparator = '/',
    this.timeSeparator = ':',
  }) : _money = MoneyFormatter(
         numerals: numerals,
         groupingSeparator: groupingSeparator,
         decimalSeparator: decimalSeparator,
         isolateNumbers: isolateNumbers,
       ),
       _dates = DateFormatter(
         numerals: numerals,
         dateSeparator: dateSeparator,
         timeSeparator: timeSeparator,
         isolateNumbers: isolateNumbers,
       );

  /// The deployment's currency pair, so an amount knows its exponent.
  final MoneyScale scale;

  /// The factory's offset, so a timestamp is shown on the business clock.
  final FactoryZone zone;

  final NumeralSystem numerals;
  final bool isolateNumbers;
  final String groupingSeparator;
  final String decimalSeparator;
  final String dateSeparator;
  final String timeSeparator;

  final MoneyFormatter _money;
  final DateFormatter _dates;

  /// The same formatter with another digit setting — what the user's setting
  /// changes, without rebuilding separators or the zone.
  AppFormatter withNumerals(NumeralSystem numerals) => AppFormatter(
    scale: scale,
    zone: zone,
    numerals: numerals,
    isolateNumbers: isolateNumbers,
    groupingSeparator: groupingSeparator,
    decimalSeparator: decimalSeparator,
    dateSeparator: dateSeparator,
    timeSeparator: timeSeparator,
  );

  /// `1,250.50` at the currency's scale.
  String money(Money amount) => _money.format(amount);

  /// `1.333` — the quantity's own places.
  String quantity(Quantity quantity) => _money.formatQuantity(quantity);

  /// `2.500000` at the price scale.
  String unitPrice(UnitPrice price) => _money.formatUnitPrice(price);

  /// `15,000.000000` at the rate scale.
  String rate(Rate rate) => _money.formatRate(rate);

  /// `15.00 %`.
  String percent(Decimal ratio, {String symbol = '%'}) =>
      _money.formatPercent(ratio, symbol: symbol);

  /// `05/01/2026`.
  String businessDate(BusinessDate date) => _dates.businessDate(date);

  /// The factory's calendar day of [instant] — the day every document is dated by.
  BusinessDate businessDateOf(DateTime instant) => zone.businessDate(instant);

  /// `dd/MM/yyyy HH:mm` of a server instant, in the factory zone and 24-hour clock.
  String dateTime(DateTime instant) => _dates.dateTime(zone.toFactory(instant));

  /// `hh:mm:ss` of a server instant, in the factory zone.
  String time(DateTime instant) => _dates.time(zone.toFactory(instant));

  /// `قبل 5 دقائق` / `5 minutes ago`, then the business date after 24 hours.
  String relative(DateTime instant, {required DateTime now, required AppLocalizations strings}) =>
      _dates.relative(instant, now: now, strings: strings, zone: zone);

  /// The factory's "today" for a server-supplied now (never the device date).
  BusinessDate today(DateTime serverNow) => zone.today(serverNow);
}
