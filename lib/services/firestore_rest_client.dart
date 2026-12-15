import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

/// Why an API call failed. The screens use this to show a clear message.
enum ApiErrorKind { offline, timeout, unauthorized, forbidden, notFound, conflict, badRequest, tooManyRequests, server, badResponse }

class ApiException implements Exception {
  const ApiException(this.kind, this.message, {this.statusCode});

  final ApiErrorKind kind;
  final String message; // friendly text for the player
  final int? statusCode;

  /// True when trying again later (when online) may work.
  bool get isTemporary =>
      kind == ApiErrorKind.offline ||
      kind == ApiErrorKind.timeout ||
      kind == ApiErrorKind.server ||
      kind == ApiErrorKind.tooManyRequests;

  @override
  String toString() => 'ApiException($kind, $statusCode): $message';
}

/// A Firestore document as returned by the REST API.
class RestDocument {
  const RestDocument({required this.id, required this.fields, required this.updateTime});

  final String id;
  final Map<String, dynamic> fields; // already converted to normal Dart values
  final String? updateTime;
}

/// Small HTTP client for the Cloud Firestore REST API (v1).
///
/// The quiz uses this instead of the Firestore SDK, so it talks to the
/// backend with standard HTTP methods:
///
///   GET    …/documents/{collection}            list documents (READ)
///   POST   …/documents/{collection}?documentId  create a document (CREATE)
///   PATCH  …/documents/{path}?updateMask…        update fields (UPDATE)
///   DELETE …/documents/{path}                    delete a document (DELETE)
///
/// Every request sends the signed-in player's Firebase ID token, so the same
/// security rules as the rest of the app apply.
class FirestoreRestClient {
  FirestoreRestClient({http.Client? client, FirebaseAuth? auth, String? projectId})
      : _client = client ?? http.Client(),
        _auth = auth ?? FirebaseAuth.instance,
        _projectId = projectId ?? Firebase.app().options.projectId;

  final http.Client _client;
  final FirebaseAuth _auth;
  final String _projectId;

  static const timeout = Duration(seconds: 12);

  Uri _uri(String path, [Map<String, dynamic>? query]) => Uri.https(
        'firestore.googleapis.com',
        '/v1/projects/$_projectId/databases/(default)/documents/$path',
        query,
      );

  // ---------------- HTTP methods ----------------

  /// GET: every document in a collection (follows page tokens).
  Future<List<RestDocument>> list(String collection) async {
    final docs = <RestDocument>[];
    String? pageToken;
    do {
      final json = await _send('GET', _uri(collection, {
        'pageSize': '100',
        if (pageToken != null) 'pageToken': pageToken,
      }));
      for (final d in (json['documents'] as List? ?? const [])) {
        docs.add(_toDocument(d as Map<String, dynamic>));
      }
      pageToken = json['nextPageToken'] as String?;
    } while (pageToken != null && pageToken.isNotEmpty);
    return docs;
  }

  /// POST: creates a document with the given id. The id is made on the
  /// phone, so sending the same result twice cannot create a duplicate.
  Future<RestDocument> create(String collection, String id, Map<String, dynamic> fields) async {
    final json = await _send('POST', _uri(collection, {'documentId': id}), body: {'fields': encodeFields(fields)});
    return _toDocument(json);
  }

  /// PATCH: changes only the listed fields. With [ifUpdateTime] the server
  /// refuses the change if the document was changed since it was read.
  Future<RestDocument> update(
    String path,
    Map<String, dynamic> fields, {
    required List<String> fieldPaths,
    String? ifUpdateTime,
  }) async {
    final uri = _uri(path, {
      'updateMask.fieldPaths': fieldPaths,
      'currentDocument.exists': ifUpdateTime == null ? 'true' : null,
      'currentDocument.updateTime': ifUpdateTime,
    }..removeWhere((_, v) => v == null));
    final json = await _send('PATCH', uri, body: {'fields': encodeFields(fields)});
    return _toDocument(json);
  }

  /// DELETE: removes a document.
  Future<void> delete(String path) async {
    await _send('DELETE', _uri(path));
  }

  // ---------------- Request + error handling ----------------

  Future<Map<String, dynamic>> _send(String method, Uri uri, {Map<String, dynamic>? body, bool retried = false}) async {
    final token = await _token(forceRefresh: retried);
    final request = http.Request(method, uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request).timeout(timeout)).timeout(timeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorKind.timeout, 'The server took too long to answer. Please try again.');
    } on http.ClientException {
      throw const ApiException(ApiErrorKind.offline, "Can't reach the server. Check your internet connection.");
    }

    // An expired sign-in token: get a fresh one and try once more.
    if (response.statusCode == 401 && !retried) {
      return _send(method, uri, body: body, retried: true);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return const {};
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } on FormatException {
        throw const ApiException(ApiErrorKind.badResponse, 'The server sent data the app could not read.');
      }
    }
    throw _errorFor(response);
  }

  Future<String> _token({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ApiException(ApiErrorKind.unauthorized, 'Please log in again.', statusCode: 401);
    }
    try {
      final token = await user.getIdToken(forceRefresh);
      if (token == null) throw const ApiException(ApiErrorKind.unauthorized, 'Please log in again.');
      return token;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') {
        throw const ApiException(ApiErrorKind.offline, "Can't reach the server. Check your internet connection.");
      }
      throw const ApiException(ApiErrorKind.unauthorized, 'Your session has expired. Please log in again.');
    }
  }

  /// Turns an HTTP error status (and Firestore's error body) into a message.
  ApiException _errorFor(http.Response r) {
    String? status;
    try {
      status = ((jsonDecode(r.body) as Map<String, dynamic>)['error'] as Map<String, dynamic>?)?['status'] as String?;
    } catch (_) {/* body was not JSON */}

    final code = r.statusCode;
    if (code == 400 && status == 'FAILED_PRECONDITION') {
      return ApiException(ApiErrorKind.conflict, 'This was changed on another device. The latest version has been loaded.', statusCode: code);
    }
    return switch (code) {
      400 => ApiException(ApiErrorKind.badRequest, 'The request was not valid.', statusCode: code),
      401 => ApiException(ApiErrorKind.unauthorized, 'Your session has expired. Please log in again.', statusCode: code),
      403 => ApiException(ApiErrorKind.forbidden, 'Not allowed: the data was not accepted by the server.', statusCode: code),
      404 => ApiException(ApiErrorKind.notFound, 'It no longer exists on the server.', statusCode: code),
      409 => ApiException(ApiErrorKind.conflict, 'It already exists on the server.', statusCode: code),
      429 => ApiException(ApiErrorKind.tooManyRequests, 'Too many requests. Please wait a moment.', statusCode: code),
      >= 500 => ApiException(ApiErrorKind.server, 'The server is having problems. Please try again later.', statusCode: code),
      _ => ApiException(ApiErrorKind.badResponse, 'Unexpected answer from the server ($code).', statusCode: code),
    };
  }

  // ---------------- Firestore JSON <-> Dart values ----------------

  RestDocument _toDocument(Map<String, dynamic> json) {
    final name = json['name'] as String?;
    if (name == null) throw const ApiException(ApiErrorKind.badResponse, 'The server sent an incomplete document.');
    return RestDocument(
      id: name.split('/').last,
      fields: decodeFields(json['fields'] as Map<String, dynamic>? ?? const {}),
      updateTime: json['updateTime'] as String?,
    );
  }

  /// Firestore sends typed values, e.g. {"integerValue": "3"}.
  static Map<String, dynamic> decodeFields(Map<String, dynamic> fields) =>
      fields.map((k, v) => MapEntry(k, decodeValue(v as Map<String, dynamic>)));

  static dynamic decodeValue(Map<String, dynamic> v) {
    if (v.containsKey('stringValue')) return v['stringValue'] as String;
    if (v.containsKey('integerValue')) return int.parse('${v['integerValue']}');
    if (v.containsKey('doubleValue')) return (v['doubleValue'] as num).toDouble();
    if (v.containsKey('booleanValue')) return v['booleanValue'] as bool;
    if (v.containsKey('timestampValue')) return DateTime.parse(v['timestampValue'] as String);
    if (v.containsKey('arrayValue')) {
      return [for (final e in ((v['arrayValue'] as Map)['values'] as List? ?? const [])) decodeValue(e as Map<String, dynamic>)];
    }
    if (v.containsKey('mapValue')) {
      return decodeFields(((v['mapValue'] as Map)['fields'] as Map<String, dynamic>?) ?? const {});
    }
    return null; // nullValue or a type the app does not use
  }

  static Map<String, dynamic> encodeFields(Map<String, dynamic> fields) =>
      fields.map((k, v) => MapEntry(k, encodeValue(v)));

  static Map<String, dynamic> encodeValue(Object? v) => switch (v) {
        null => {'nullValue': null},
        String s => {'stringValue': s},
        bool b => {'booleanValue': b},
        int i => {'integerValue': '$i'},
        double d => {'doubleValue': d},
        DateTime t => {'timestampValue': t.toUtc().toIso8601String()},
        List l => {'arrayValue': {'values': [for (final e in l) encodeValue(e)]}},
        Map<String, dynamic> m => {'mapValue': {'fields': encodeFields(m)}},
        _ => throw ArgumentError('Unsupported value: $v'),
      };
}
