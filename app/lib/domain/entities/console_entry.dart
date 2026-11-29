enum ConsoleOrigin { user, device }

class ConsoleEntry {
  final String text;
  final ConsoleOrigin origin;
  final DateTime timestamp;

  const ConsoleEntry({
    required this.text,
    required this.origin,
    required this.timestamp,
  });
}
