class GoogleCalendarEventSnapshot {
  const GoogleCalendarEventSnapshot({
    required this.id,
    required this.title,
    required this.start,
    this.end,
    this.location,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime? end;
  final String? location;
}

class GoogleEmailSnapshot {
  const GoogleEmailSnapshot({
    required this.id,
    required this.subject,
    required this.from,
    required this.receivedAt,
    required this.snippet,
  });

  final String id;
  final String subject;
  final String from;
  final DateTime receivedAt;
  final String snippet;
}

class GoogleAccountInfo {
  const GoogleAccountInfo({
    required this.email,
    required this.displayName,
    required this.photoUrl,
  });

  final String email;
  final String? displayName;
  final String? photoUrl;
}
