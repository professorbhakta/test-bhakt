import 'package:flutter_test/flutter_test.dart';
import 'package:work_hub/core/models/dump_item.dart';

void main() {
  test('DumpItem round-trips through JSON', () {
    final item = DumpItem(
      id: 'test-id',
      content: 'Follow up with client on WhatsApp',
      source: DumpSource.paste,
      createdAt: DateTime(2026, 6, 3, 10, 30),
      title: 'Client follow-up',
    );

    final restored = DumpItem.fromJson(item.toJson());

    expect(restored.id, item.id);
    expect(restored.content, item.content);
    expect(restored.source, DumpSource.paste);
    expect(restored.title, 'Client follow-up');
    expect(restored.status, DumpStatus.raw);
  });
}
