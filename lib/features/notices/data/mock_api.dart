import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/notice.dart';

class MockApi extends Interceptor {
  bool failLoad = false, failSave = false, empty = false;
  final _prefs = SharedPreferencesAsync();
  List<Map<String, dynamic>>? _rows;
  Future<List<Map<String, dynamic>>> _seed() async {
    final json = jsonDecode(await rootBundle.loadString('assets/notices.json'));
    final rows = (json['notices'] as List).cast<Map<String, dynamic>>();
    final saved = await _prefs.getStringList('readIds') ?? [];
    for (final row in rows) {
      if (saved.contains(row['id'])) row['is_read'] = true;
    }
    return rows;
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final load = options.method == 'GET';
    final fail = load ? failLoad : failSave;
    if (load) {
      failLoad = false;
    } else {
      failSave = false;
    }
    try {
      await Future<void>.delayed(Duration(milliseconds: load ? 5000 : 500));
      if (fail ||
          (await Connectivity().checkConnectivity()).contains(
            ConnectivityResult.none,
          )) {
        throw StateError('Offline');
      }
      final rows = _rows ??= await _seed();
      final parts = options.uri.pathSegments;
      Map<String, dynamic> response;
      if (load && options.path == '/notices') {
        final unread = options.queryParameters['filter'] == 'unread';
        response = {
          'server_time': DateTime.now().toUtc().toIso8601String(),
          'notices': [
            for (final r in rows)
              if (!empty && (!unread || !r['is_read'])) Map.of(r),
          ],
        };
      } else if (options.method == 'POST' &&
          (options.path == '/notices/read-all' ||
              (parts.length == 3 &&
                  parts.first == 'notices' &&
                  parts.last == 'read'))) {
        final all = parts.length == 2;
        final targets = all
            ? rows
            : [rows.singleWhere((r) => r['id'] == parts[1])];
        final changed = targets.where((r) => !r['is_read']).toList();
        // Publish to memory only after the durable write succeeds.
        await _prefs.setStringList('readIds', [
          for (final r in rows)
            if (r['is_read'] || changed.contains(r)) r['id'] as String,
        ]);
        for (final r in changed) {
          r['is_read'] = true;
        }
        response = all
            ? {'updated': changed.length}
            : {'id': parts[1], 'is_read': true};
      } else {
        throw UnsupportedError(options.path);
      }
      handler.resolve(
        Response(requestOptions: options, statusCode: 200, data: response),
      );
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }
}

class DioNotices implements NoticeRepository {
  DioNotices(MockApi api) {
    _client.interceptors.add(api);
  }
  final _client = Dio();
  @override
  Future<List<Notice>> fetch({bool unreadOnly = false}) async {
    final response = await _client.get(
      '/notices',
      queryParameters: ifUnread(unreadOnly),
    );
    return [
      for (final row in response.data['notices'])
        Notice(
          id: row['id'],
          category: row['category'],
          time: row['published_at'],
          titleEn: row['title_en'],
          titleBn: row['title_bn'],
          bodyEn: row['body_en'],
          bodyBn: row['body_bn'],
          read: row['is_read'],
        ),
    ];
  }

  Map<String, String> ifUnread(bool enabled) =>
      enabled ? {'filter': 'unread'} : {};
  @override
  Future<void> markRead(String? id) async {
    await _client.post(id == null ? '/notices/read-all' : '/notices/$id/read');
  }
}
