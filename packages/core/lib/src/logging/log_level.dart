/// How loud a log record is.
///
/// The order matters: a logger with a threshold drops everything quieter than
/// it, so `debug` in development and `warning` in production is a single
/// configuration value.
enum LogLevel {
  debug(10),
  info(20),
  warning(30),
  error(40);

  const LogLevel(this.severity);

  final int severity;

  /// Whether a record at [level] passes a logger set to this threshold.
  bool allows(LogLevel level) => level.severity >= severity;
}
