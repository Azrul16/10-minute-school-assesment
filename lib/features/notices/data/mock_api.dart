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
      final response = switch ((options.method, options.uri.pathSegments)) {
        ('GET', ['notices']) => _list(
          rows,
          unreadOnly: options.queryParameters['filter'] == 'unread',
        ),
        ('POST', ['notices', 'read-all']) => await _save(rows),
        ('POST', ['notices', final id, 'read']) => await _save(rows, id),
        _ => throw UnsupportedError(options.path),
      };
      handler.resolve(
        Response(requestOptions: options, statusCode: 200, data: response),
      );
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }

  Map<String, dynamic> _list(
    List<Map<String, dynamic>> rows, {
    required bool unreadOnly,
  }) => {
    'server_time': DateTime.now().toUtc().toIso8601String(),
    'notices': [
      for (final row in rows)
        if (!empty && (!unreadOnly || row['is_read'] == false)) Map.of(row),
    ],
  };

  Future<Map<String, dynamic>> _save(
    List<Map<String, dynamic>> rows, [
    String? id,
  ]) async {
    final targets = id == null
        ? rows
        : [rows.singleWhere((row) => row['id'] == id)];
    final changed = targets.where((row) => row['is_read'] == false).toSet();

    // A failed write must leave the next GET unchanged.
    await _prefs.setStringList('readIds', [
      for (final row in rows)
        if (row['is_read'] == true || changed.contains(row))
          row['id'] as String,
    ]);
    for (final row in changed) {
      row['is_read'] = true;
    }
    return id == null
        ? {'updated': changed.length}
        : {'id': id, 'is_read': true};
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
      queryParameters: {if (unreadOnly) 'filter': 'unread'},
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

  @override
  Future<void> markRead(String? id) async {
    await _client.post(id == null ? '/notices/read-all' : '/notices/$id/read');
  }
}
