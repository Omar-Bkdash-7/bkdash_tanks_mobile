/// A money posting whose answer is not known yet.
///
/// The record is persisted before the request leaves the device, so a timeout,
/// a process kill or a lost network never loses the [idempotencyKey]: the retry
/// replays it instead of posting twice (design/08, ADR S02). [verified] is set
/// only after a status check found no unresolved posting; discard is offered
/// then and not before.
final class BkdPendingSubmission {
  const BkdPendingSubmission({
    required this.id,
    required this.idempotencyKey,
    required this.title,
    required this.createdAt,
    this.subtitle,
    this.amountLabel,
    this.verified = false,
  });

  factory BkdPendingSubmission.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final key = json['idempotencyKey'];
    final title = json['title'];
    final createdAt = json['createdAt'];
    if (id is! String || key is! String || title is! String || createdAt is! String) {
      throw const FormatException('a pending submission needs id, key, title and createdAt');
    }
    final subtitle = json['subtitle'];
    final amountLabel = json['amountLabel'];
    final verified = json['verified'];
    if (subtitle != null && subtitle is! String) {
      throw const FormatException('a pending submission subtitle must be text');
    }
    if (amountLabel != null && amountLabel is! String) {
      throw const FormatException('a pending submission amount must be text');
    }
    if (verified != null && verified is! bool) {
      throw const FormatException('a pending submission verified flag must be boolean');
    }
    return BkdPendingSubmission(
      id: id,
      idempotencyKey: key,
      title: title,
      createdAt: DateTime.parse(createdAt),
      subtitle: subtitle as String?,
      amountLabel: amountLabel as String?,
      verified: verified as bool? ?? false,
    );
  }

  final String id;

  /// The `Idempotency-Key` of the write; reused by every retry.
  final String idempotencyKey;

  final String title;
  final String? subtitle;

  /// The already-formatted amount, so the store never needs a locale.
  final String? amountLabel;

  final DateTime createdAt;

  /// Whether a status check found the posting resolved.
  final bool verified;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'idempotencyKey': idempotencyKey,
    'title': title,
    if (subtitle != null) 'subtitle': subtitle,
    if (amountLabel != null) 'amountLabel': amountLabel,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'verified': verified,
  };

  BkdPendingSubmission copyWith({String? subtitle, String? amountLabel, bool? verified}) =>
      BkdPendingSubmission(
        id: id,
        idempotencyKey: idempotencyKey,
        title: title,
        createdAt: createdAt,
        subtitle: subtitle ?? this.subtitle,
        amountLabel: amountLabel ?? this.amountLabel,
        verified: verified ?? this.verified,
      );

  @override
  bool operator ==(Object other) =>
      other is BkdPendingSubmission &&
      other.id == id &&
      other.idempotencyKey == idempotencyKey &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.amountLabel == amountLabel &&
      other.createdAt == createdAt &&
      other.verified == verified;

  @override
  int get hashCode =>
      Object.hash(id, idempotencyKey, title, subtitle, amountLabel, createdAt, verified);
}
