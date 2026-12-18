import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multiplatform_project/data/friends_api.dart';
import 'package:multiplatform_project/main.dart';
import 'package:multiplatform_project/models/quest.dart';
import 'package:multiplatform_project/state/account_provider.dart';

void main() {
  testWidgets(
      'register, refresh after connection loss, invite, accept, rank and sign out',
      (tester) async {
    final token = newRecordId();
    var offline = true;
    final pending = Completer<void>();
    final transport = MockClient((request) async {
      final data = jsonDecode(request.body);
      if (request.url.path == '/register') {
        return http.Response(
            jsonEncode(
                {'id': newRecordId(), 'name': data['name'], 'token': token}),
            200);
      }
      expect(request.headers['authorization'], 'Bearer $token');
      if (request.url.path == '/logout') return http.Response('{}', 200);
      if (offline) {
        await pending.future;
        throw http.ClientException('Disconnected');
      }
      final accepted = data['action'] == 'accept';
      return http.Response(
          jsonEncode({
            'ranking': [
              if (accepted) {'name': 'birch', 'xp': 45},
              {'name': 'alba', 'xp': 0},
            ],
            'outgoing': [if (data['action'] == 'invite') data['name']],
            'incoming': [if (!accepted) 'birch'],
            'blocked': [],
          }),
          200);
    });
    await tester.pumpWidget(ProviderScope(overrides: [
      friendsApiProvider.overrideWithValue(FriendsApi(transport)),
    ], child: const FocusQuest()));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Friends'));
    await tap(find.text('Sign in or register'));
    await tap(find.text('Create account'));
    await tester.enterText(find.byType(TextField).first, 'alba');
    await tester.enterText(find.byType(TextField).last, newRecordId());
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Retry refresh'), findsOneWidget);
    offline = false;
    await tap(find.text('Retry refresh'));
    expect(find.text('@alba'), findsOneWidget);
    expect(find.textContaining('Your ranking will include'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cedar');
    await tap(find.byTooltip('Send invitation'));
    expect(find.text('Invitation sent'), findsOneWidget);
    await tap(find.text('Accept'));
    expect(find.text('45 XP'), findsOneWidget);
    await tap(find.text('Sign out'));
    expect(find.text('Sign in or register'), findsOneWidget);
    expect(find.text('45 XP'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
