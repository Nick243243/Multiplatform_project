import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/friends.dart';
import '../models/quest.dart';
import '../models/study_session.dart';

class ApiFailure implements Exception {
  const ApiFailure(this.message, {this.status});
  final String message;
  final int? status;
}

class FriendsApi {
  FriendsApi(this.client,
      {this.baseUrl = const String.fromEnvironment('FOCUSQUEST_API',
          defaultValue: 'http://127.0.0.1:8787')});

  final http.Client client;
  final String baseUrl;

  Future<Map<String, dynamic>> _post(String route,
      {Account? account, Map<String, Object> body = const {}}) async {
    try {
      final response = await client
          .post(Uri.parse('$baseUrl/$route'),
              headers: {
                'Content-Type': 'application/json',
                if (account != null) 'Authorization': 'Bearer ${account.token}',
              },
              body: jsonEncode(body))
          .timeout(Duration(seconds: route == 'start' ? 3 : 8));
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is! Map<String, dynamic>) throw const FormatException();
      if (response.statusCode != 200) {
        throw ApiFailure(json['error'] as String? ?? 'Request failed.',
            status: response.statusCode);
      }
      return json;
    } on TimeoutException {
      throw const ApiFailure('The server took too long to respond.');
    } on http.ClientException {
      throw const ApiFailure(
          'Cannot reach the Friends server. Check your connection.');
    } on FormatException {
      throw const ApiFailure(
          'The Friends server returned an invalid response.');
    }
  }

  Future<Account> authenticate(String name, String password,
      {required bool register}) async {
    final json = await _post(register ? 'register' : 'login', body: {
      'name': name.trim(),
      'password': password,
    });
    final id = json['id'];
    if (id is! String ||
        !RegExp(r'^[0-9a-f]{32}$').hasMatch(id) ||
        json['name'] is! String ||
        json['token'] is! String) {
      throw const ApiFailure('Invalid sign-in response.');
    }
    return Account(
        id: id, name: json['name'] as String, token: json['token'] as String);
  }

  Future<void> logout(Account account) async {
    await _post('logout', account: account);
  }

  Future<FriendsBoard> board(Account account) async =>
      FriendsBoard.fromJson(await _post('friends', account: account));

  Future<FriendsBoard> change(
          Account account, String action, String name) async =>
      FriendsBoard.fromJson(await _post('connections',
          account: account, body: {'name': name.trim(), 'action': action}));

  Future<bool> registerTimer(Account account, String id, Quest quest) async {
    final result = await _post('start', account: account, body: {
      'id': id,
      'minutes': quest.minutes,
      'difficulty': quest.difficulty.name,
    });
    return result['registered'] == true;
  }

  Future<void> finish(Account account, SessionResult result) async {
    final response = await _post('finish', account: account, body: {
      'id': result.session.id,
      'outcome': result.status.name,
    });
    if (response['outcome'] != result.status.name || response['xp'] is! int) {
      throw const ApiFailure(
          'The server has a different result for this session.',
          status: 422);
    }
  }
}
