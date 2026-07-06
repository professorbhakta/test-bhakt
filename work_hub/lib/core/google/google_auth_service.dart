import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:googleapis/gmail/v1.dart' as gmail;

import '../models/google_snapshot.dart';

/// Google OAuth scopes for personal MVP.
/// Add your OAuth client IDs in Google Cloud Console — see README.
const googleScopes = <String>[
  'email',
  'https://www.googleapis.com/auth/calendar.readonly',
  'https://www.googleapis.com/auth/gmail.readonly',
];

class GoogleAuthService {
  GoogleAuthService({GoogleSignIn? signIn})
      : _signIn = signIn ??
            GoogleSignIn(
              scopes: googleScopes,
            );

  final GoogleSignIn _signIn;

  GoogleSignInAccount? get currentUser => _signIn.currentUser;

  Stream<GoogleSignInAccount?> get authStateChanges => _signIn.onCurrentUserChanged;

  Future<GoogleAccountInfo?> signIn() async {
    final account = await _signIn.signIn();
    if (account == null) return null;
    return GoogleAccountInfo(
      email: account.email,
      displayName: account.displayName,
      photoUrl: account.photoUrl,
    );
  }

  Future<void> signOut() => _signIn.signOut();

  Future<bool> get isSignedIn async {
    return _signIn.currentUser != null || await _signIn.signInSilently() != null;
  }

  Future<GoogleAccountInfo?> getAccountInfo() async {
    final account = _signIn.currentUser ?? await _signIn.signInSilently();
    if (account == null) return null;
    return GoogleAccountInfo(
      email: account.email,
      displayName: account.displayName,
      photoUrl: account.photoUrl,
    );
  }
}

class GoogleDataService {
  GoogleDataService(this._signIn);

  final GoogleSignIn _signIn;

  Future<List<GoogleCalendarEventSnapshot>> fetchUpcomingEvents({
    int maxResults = 10,
  }) async {
    final client = await _signIn.authenticatedClient();
    if (client == null) return [];

    try {
      final api = calendar.CalendarApi(client);
      final now = DateTime.now().toUtc();
      final response = await api.events.list(
        'primary',
        maxResults: maxResults,
        singleEvents: true,
        orderBy: 'startTime',
        timeMin: now,
      );

      return (response.items ?? [])
          .where((event) => event.start?.dateTime != null || event.start?.date != null)
          .map((event) {
        final start = event.start?.dateTime ?? event.start?.date;
        final end = event.end?.dateTime ?? event.end?.date;
        return GoogleCalendarEventSnapshot(
          id: event.id ?? event.summary ?? '',
          title: event.summary ?? '(No title)',
          start: start ?? now,
          end: end,
          location: event.location,
        );
      }).toList();
    } finally {
      client.close();
    }
  }

  Future<List<GoogleEmailSnapshot>> fetchRecentEmails({
    int maxResults = 10,
  }) async {
    final client = await _signIn.authenticatedClient();
    if (client == null) return [];

    try {
      final api = gmail.GmailApi(client);
      final list = await api.users.messages.list(
        'me',
        maxResults: maxResults,
        q: 'in:inbox newer_than:7d',
      );

      final messages = list.messages ?? [];
      final results = <GoogleEmailSnapshot>[];

      for (final message in messages) {
        if (message.id == null) continue;
        final full = await api.users.messages.get('me', message.id!);
        final headers = full.payload?.headers ?? [];
        final subject = _header(headers, 'Subject') ?? '(No subject)';
        final from = _header(headers, 'From') ?? 'Unknown';
        final dateHeader = _header(headers, 'Date');
        final receivedAt = dateHeader != null
            ? DateTime.tryParse(dateHeader) ?? DateTime.now()
            : DateTime.fromMillisecondsSinceEpoch(
                int.tryParse(full.internalDate ?? '') ?? 0,
              );

        results.add(
          GoogleEmailSnapshot(
            id: message.id!,
            subject: subject,
            from: from,
            receivedAt: receivedAt,
            snippet: full.snippet ?? '',
          ),
        );
      }

      return results;
    } finally {
      client.close();
    }
  }

  String? _header(List<gmail.MessagePartHeader> headers, String name) {
    for (final header in headers) {
      if (header.name?.toLowerCase() == name.toLowerCase()) {
        return header.value;
      }
    }
    return null;
  }
}
