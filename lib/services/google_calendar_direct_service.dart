import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:leavego_app/config/google_calendar_config.dart';
import 'package:leavego_app/models/google_calendar_response.dart';
import 'package:leavego_app/services/google_calendar_auth_service.dart';

/// Fetches events from Google Calendar API v3 (no TaskBulls backend).
class GoogleCalendarDirectService {
  GoogleCalendarDirectService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _calendarListUrl = 'https://www.googleapis.com/calendar/v3/users/me/calendarList';

  /// Calendars still paginating during [fetchEvents] load-more.
  final Map<String, String?> _pageTokensByCalendar = <String, String?>{};
  List<String> _activeCalendarIds = <String>[];

  Future<GoogleCalendarEventsPageData> fetchEvents({
    required DateTime timeMin,
    required DateTime timeMax,
    int maxResults = GoogleCalendarConfig.defaultEventsPerPage,
    String? pageToken,
    bool allowInteractiveAuth = false,
  }) async {
    final auth = GoogleCalendarAuthService.instance;
    var accessToken = await auth.getCalendarAccessToken(
      interactiveIfNeeded: allowInteractiveAuth,
    );

    final refresh = pageToken == null || pageToken.trim().isEmpty;
    if (refresh) {
      _pageTokensByCalendar.clear();
      _activeCalendarIds = await _fetchSelectedCalendarIds(
        accessToken: accessToken,
        allowInteractiveAuth: allowInteractiveAuth,
      );
      for (final id in _activeCalendarIds) {
        _pageTokensByCalendar[id] = null;
      }
      if (kDebugMode) {
        debugPrint('Google Calendar: loading ${ _activeCalendarIds.length} visible calendar(s)');
      }
    } else if (_activeCalendarIds.isEmpty) {
      _activeCalendarIds = await _fetchSelectedCalendarIds(
        accessToken: accessToken,
        allowInteractiveAuth: allowInteractiveAuth,
      );
    }

    final perCalendarMax = maxResults.clamp(25, 250);

    try {
      final merged = await _fetchNextEventBatch(
        accessToken: accessToken,
        timeMin: timeMin,
        timeMax: timeMax,
        maxResultsPerCalendar: perCalendarMax,
        allowInteractiveAuth: allowInteractiveAuth,
      );
      return merged;
    } on GoogleCalendarAuthException {
      rethrow;
    } on SocketException {
      throw Exception('No internet connection. Check your network and try again.');
    } on HttpException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<GoogleCalendarEventsPageData> _fetchNextEventBatch({
    required String accessToken,
    required DateTime timeMin,
    required DateTime timeMax,
    required int maxResultsPerCalendar,
    required bool allowInteractiveAuth,
  }) async {
    final futures = <Future<List<GoogleCalendarEventItem>>>[];
    for (final calendarId in _activeCalendarIds) {
      final pageToken = _pageTokensByCalendar[calendarId];
      if (pageToken == '') continue;

      futures.add(
        _fetchOneCalendarPage(
          accessToken: accessToken,
          calendarId: calendarId,
          timeMin: timeMin,
          timeMax: timeMax,
          maxResults: maxResultsPerCalendar,
          pageToken: pageToken,
          allowInteractiveAuth: allowInteractiveAuth,
        ).then((page) {
          if (page.nextPageToken != null && page.nextPageToken!.trim().isNotEmpty) {
            _pageTokensByCalendar[calendarId] = page.nextPageToken;
          } else {
            _pageTokensByCalendar[calendarId] = '';
          }
          if (kDebugMode && page.items.isNotEmpty) {
            debugPrint('Google Calendar "$calendarId": ${page.items.length} event(s) in batch');
          }
          return page.items;
        }),
      );
    }

    final chunks = await Future.wait(futures);
    final items = <GoogleCalendarEventItem>[];
    for (final chunk in chunks) {
      items.addAll(chunk);
    }
    items.sort(GoogleCalendarEventItem.compareByStart);

    final hasMore = _pageTokensByCalendar.values.any((t) => t != null && t.isNotEmpty);

    return GoogleCalendarEventsPageData(
      items: items,
      nextPageToken: hasMore ? 'more' : null,
    );
  }

  Future<GoogleCalendarEventsPageData> _fetchOneCalendarPage({
    required String accessToken,
    required String calendarId,
    required DateTime timeMin,
    required DateTime timeMax,
    required int maxResults,
    required String? pageToken,
    required bool allowInteractiveAuth,
  }) async {
    var token = accessToken;
    http.Response response;
    try {
      response = await _getEvents(
        accessToken: token,
        calendarId: calendarId,
        timeMin: timeMin,
        timeMax: timeMax,
        maxResults: maxResults,
        pageToken: pageToken,
      );
    } on SocketException {
      throw Exception('No internet connection. Check your network and try again.');
    }

    if (response.statusCode == 401) {
      token = await GoogleCalendarAuthService.instance.refreshAccessTokenAfterUnauthorized(token);
      response = await _getEvents(
        accessToken: token,
        calendarId: calendarId,
        timeMin: timeMin,
        timeMax: timeMax,
        maxResults: maxResults,
        pageToken: pageToken,
      );
    }

    if (response.statusCode == 401) {
      if (allowInteractiveAuth) {
        token = await GoogleCalendarAuthService.instance.getCalendarAccessToken(
          interactiveIfNeeded: true,
        );
        response = await _getEvents(
          accessToken: token,
          calendarId: calendarId,
          timeMin: timeMin,
          timeMax: timeMax,
          maxResults: maxResults,
          pageToken: pageToken,
        );
      } else {
        throw const GoogleCalendarAuthException(
          GoogleCalendarAuthException.codeSessionExpired,
          'Google Calendar authorization expired. Connect again from Profile.',
        );
      }
    }

    if (response.statusCode == 403) {
      throw const GoogleCalendarAuthException(
        GoogleCalendarAuthException.codePermissionRevoked,
        'Google Calendar access was revoked. Connect again from Profile.',
      );
    }

    if (response.statusCode == 404) {
      return const GoogleCalendarEventsPageData(items: <GoogleCalendarEventItem>[]);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = _extractGoogleError(response.body);
      throw Exception(message ?? 'Google Calendar request failed (${response.statusCode})');
    }

    return _parseEventsPage(response.body, calendarId: calendarId);
  }

  Future<List<String>> _fetchSelectedCalendarIds({
    required String accessToken,
    required bool allowInteractiveAuth,
  }) async {
    var token = accessToken;
    final ids = <String>[];
    String? listPageToken;

    do {
      http.Response response;
      try {
        response = await _getCalendarList(accessToken: token, pageToken: listPageToken);
      } on SocketException {
        throw Exception('No internet connection. Check your network and try again.');
      }

      if (response.statusCode == 401) {
        token = await GoogleCalendarAuthService.instance.refreshAccessTokenAfterUnauthorized(token);
        response = await _getCalendarList(accessToken: token, pageToken: listPageToken);
      }

      if (response.statusCode == 401 && allowInteractiveAuth) {
        token = await GoogleCalendarAuthService.instance.getCalendarAccessToken(
          interactiveIfNeeded: true,
        );
        response = await _getCalendarList(accessToken: token, pageToken: listPageToken);
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (ids.isEmpty) return <String>['primary'];
        break;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) break;

      final itemsRaw = decoded['items'];
      if (itemsRaw is List) {
        for (final raw in itemsRaw) {
          if (raw is! Map<String, dynamic>) continue;
          if (raw['selected'] == false) continue;
          if (raw['hidden'] == true) continue;
          final id = raw['id']?.toString().trim();
          if (id != null && id.isNotEmpty) ids.add(id);
        }
      }

      listPageToken = decoded['nextPageToken']?.toString();
    } while (listPageToken != null && listPageToken.trim().isNotEmpty);

    if (ids.isEmpty) return <String>['primary'];
    return ids;
  }

  Future<http.Response> _getCalendarList({
    required String accessToken,
    String? pageToken,
  }) async {
    final query = <String, String>{
      'maxResults': '250',
      if (pageToken != null && pageToken.trim().isNotEmpty) 'pageToken': pageToken.trim(),
    };
    final uri = Uri.parse(_calendarListUrl).replace(queryParameters: query);
    return _client.get(
      uri,
      headers: <String, String>{'Authorization': 'Bearer $accessToken'},
    );
  }

  Future<http.Response> _getEvents({
    required String accessToken,
    required String calendarId,
    required DateTime timeMin,
    required DateTime timeMax,
    required int maxResults,
    String? pageToken,
  }) async {
    final encodedCalendarId = Uri.encodeComponent(calendarId);
    final eventsUrl =
        'https://www.googleapis.com/calendar/v3/calendars/$encodedCalendarId/events';

    final query = <String, String>{
      'timeMin': timeMin.toUtc().toIso8601String(),
      'timeMax': timeMax.toUtc().toIso8601String(),
      'singleEvents': 'true',
      'orderBy': 'startTime',
      'maxResults': '$maxResults',
      'showDeleted': 'false',
      if (pageToken != null && pageToken.trim().isNotEmpty) 'pageToken': pageToken.trim(),
    };

    final uri = Uri.parse(eventsUrl).replace(queryParameters: query);
    return _client.get(
      uri,
      headers: <String, String>{'Authorization': 'Bearer $accessToken'},
    );
  }

  GoogleCalendarEventsPageData _parseEventsPage(String body, {required String calendarId}) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected Google Calendar response');
    }

    final itemsRaw = decoded['items'];
    final items = itemsRaw is List
        ? itemsRaw
              .whereType<Map<String, dynamic>>()
              .map((json) => GoogleCalendarEventItem.fromGoogleApiJson(json, calendarId: calendarId))
              .toList()
        : <GoogleCalendarEventItem>[];

    return GoogleCalendarEventsPageData(
      items: items,
      nextPageToken: decoded['nextPageToken']?.toString(),
    );
  }

  String? _extractGoogleError(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final err = decoded['error'];
        if (err is Map<String, dynamic>) {
          final msg = err['message'];
          if (msg is String && msg.isNotEmpty) return msg;
        }
      }
    } catch (_) {}
    return null;
  }
}
