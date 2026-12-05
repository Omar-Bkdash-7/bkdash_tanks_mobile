/// The field errors of one refusal, keyed by the path the server sent.
///
/// A `422` answers `fields: [{path, message}]`, and the form shows each
/// message under its field (design/06: inline for field errors). This value
/// object is the one shape every form reads, so a screen never walks the raw
/// envelope's list itself, and a path the server renames shows up as a missing
/// key here — a test can catch it — instead of a silently blank field.
final class FieldErrors {
  const FieldErrors(this._byPath);

  /// Groups the server's messages by path, dropping a path with none.
  factory FieldErrors.from(Map<String, List<String>> fieldErrors) {
    final byPath = <String, List<String>>{};
    for (final entry in fieldErrors.entries) {
      final messages = [
        for (final message in entry.value)
          if (message.trim().isNotEmpty) message.trim(),
      ];
      if (messages.isNotEmpty) byPath[entry.key] = List.unmodifiable(messages);
    }
    return FieldErrors(Map.unmodifiable(byPath));
  }

  final Map<String, List<String>> _byPath;

  /// The paths that failed; a form asks `contains` before it renders a field.
  Iterable<String> get paths => _byPath.keys;

  /// Whether no field failed.
  bool get isEmpty => _byPath.isEmpty;

  /// Whether not one field failed.
  bool get isNotEmpty => _byPath.isNotEmpty;

  /// The messages the server sent for [path], or null when it accepted it.
  List<String>? messagesFor(String path) => _byPath[path];

  /// The first message for [path] on one line, for a field that shows one.
  ///
  /// Several messages join with a newline; a field shows them all rather than
  /// silently dropping every reason but the first.
  String? operator [](String path) => _byPath[path]?.join('\n');

  /// Whether [path] failed, so a form skips the red border on accepted fields.
  bool has(String path) => _byPath.containsKey(path);

  @override
  String toString() => 'FieldErrors(${_byPath.keys.join(', ')})';
}
