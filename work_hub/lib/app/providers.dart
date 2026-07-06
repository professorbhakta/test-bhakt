import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/google/google_auth_service.dart';
import '../core/models/dump_item.dart';
import '../core/models/google_snapshot.dart';
import '../core/storage/dump_repository.dart';

final dumpRepositoryProvider = Provider<DumpRepository>((ref) {
  throw UnimplementedError('DumpRepository must be overridden at startup');
});

final googleSignInProvider = Provider<GoogleSignIn>((ref) {
  return GoogleSignIn(scopes: googleScopes);
});

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return GoogleAuthService(signIn: ref.watch(googleSignInProvider));
});

final googleDataServiceProvider = Provider<GoogleDataService>((ref) {
  return GoogleDataService(ref.watch(googleSignInProvider));
});

final googleAccountProvider = FutureProvider<GoogleAccountInfo?>((ref) async {
  return ref.watch(googleAuthServiceProvider).getAccountInfo();
});

final dumpItemsProvider =
    StateNotifierProvider<DumpItemsNotifier, List<DumpItem>>((ref) {
  return DumpItemsNotifier(ref.watch(dumpRepositoryProvider));
});

class DumpItemsNotifier extends StateNotifier<List<DumpItem>> {
  DumpItemsNotifier(this._repository) : super(_repository.getActive()) {
    _refresh();
  }

  final DumpRepository _repository;

  void _refresh() {
    state = _repository.getActive();
  }

  Future<void> addDump({
    required String content,
    DumpSource source = DumpSource.manual,
    String? title,
    Map<String, String>? metadata,
  }) async {
    await _repository.add(
      content: content,
      source: source,
      title: title,
      metadata: metadata,
    );
    _refresh();
  }

  Future<void> triage(String id) async {
    await _repository.markTriaged(id);
    _refresh();
  }

  Future<void> archive(String id) async {
    await _repository.archive(id);
    _refresh();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    _refresh();
  }
}

final googleEventsProvider =
    FutureProvider<List<GoogleCalendarEventSnapshot>>((ref) async {
  final account = await ref.watch(googleAccountProvider.future);
  if (account == null) return [];
  return ref.watch(googleDataServiceProvider).fetchUpcomingEvents();
});

final googleEmailsProvider =
    FutureProvider<List<GoogleEmailSnapshot>>((ref) async {
  final account = await ref.watch(googleAccountProvider.future);
  if (account == null) return [];
  return ref.watch(googleDataServiceProvider).fetchRecentEmails();
});
