enum DumpSource {
  manual,
  paste,
  share,
  googleGmail,
  googleCalendar,
}

enum DumpStatus {
  raw,
  triaged,
  archived,
}

class DumpItem {
  DumpItem({
    required this.id,
    required this.content,
    required this.source,
    required this.createdAt,
    this.status = DumpStatus.raw,
    this.title,
    this.metadata = const {},
  });

  final String id;
  final String content;
  final DumpSource source;
  final DateTime createdAt;
  final DumpStatus status;
  final String? title;
  final Map<String, String> metadata;

  String get preview {
    final text = content.trim();
    if (text.length <= 120) return text;
    return '${text.substring(0, 120)}…';
  }

  DumpItem copyWith({
    String? content,
    DumpSource? source,
    DumpStatus? status,
    String? title,
    Map<String, String>? metadata,
  }) {
    return DumpItem(
      id: id,
      content: content ?? this.content,
      source: source ?? this.source,
      createdAt: createdAt,
      status: status ?? this.status,
      title: title ?? this.title,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'source': source.name,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'title': title,
        'metadata': metadata,
      };

  factory DumpItem.fromJson(Map<String, dynamic> json) {
    return DumpItem(
      id: json['id'] as String,
      content: json['content'] as String,
      source: DumpSource.values.byName(json['source'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: DumpStatus.values.byName(json['status'] as String),
      title: json['title'] as String?,
      metadata: Map<String, String>.from(
        (json['metadata'] as Map?)?.cast<String, String>() ?? {},
      ),
    );
  }
}
