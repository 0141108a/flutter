extension DateLabel on DateTime {
  String get label {
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$year-$m-$d';
  }
}

extension AgeLabel on Duration {
  String get ago {
    if (inMinutes < 1) {
      return 'just now';
    }
    if (inMinutes < 60) {
      return '$inMinutes min ago';
    }
    if (inHours < 24) {
      return '$inHours h ago';
    }
    return '$inDays d ago';
  }
}
