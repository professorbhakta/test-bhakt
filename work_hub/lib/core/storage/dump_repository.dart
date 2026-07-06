import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/dump_item.dart';

const _boxName = 'dump_inbox';

class DumpRepository {
  DumpRepository(this._box);

  final Box<dynamic> _box;
  static const _uuid = Uuid();

  static Future<DumpRepository> open() async {
    final box = await Hive.openBox<dynamic>(_boxName);
    return DumpRepository(box);
  }

  List<DumpItem> getAll() {
    return _box.values
        .map((e) => DumpItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<DumpItem> getActive() {
    return getAll()
        .where((item) => item.status != DumpStatus.archived)
        .toList();
  }

  List<DumpItem> getRaw() {
    return getActive().where((item) => item.status == DumpStatus.raw).toList();
  }

  Future<DumpItem> add({
    required String content,
    DumpSource source = DumpSource.manual,
    String? title,
    Map<String, String>? metadata,
  }) async {
    final item = DumpItem(
      id: _uuid.v4(),
      content: content.trim(),
      source: source,
      createdAt: DateTime.now(),
      title: title,
      metadata: metadata ?? {},
    );
    await _box.put(item.id, item.toJson());
    return item;
  }

  Future<void> update(DumpItem item) async {
    await _box.put(item.id, item.toJson());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> markTriaged(String id) async {
    final items = getAll();
    final index = items.indexWhere((e) => e.id == id);
    if (index == -1) return;
    await update(items[index].copyWith(status: DumpStatus.triaged));
  }

  Future<void> archive(String id) async {
    final items = getAll();
    final index = items.indexWhere((e) => e.id == id);
    if (index == -1) return;
    await update(items[index].copyWith(status: DumpStatus.archived));
  }
}
