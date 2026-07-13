import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/achievement.dart';
import '../models/activity.dart';
import '../models/app_notification.dart';
import '../models/assignment.dart';
import '../models/auth_user.dart';
import '../models/chat_message.dart';
import '../models/course.dart';
import '../models/mood.dart';
import '../models/resource.dart';
import '../models/schedule_item.dart';
import '../models/semester_record.dart';
import '../models/student_profile.dart';
import '../models/teaching.dart';

/// Thrown when the backend returns a non-2xx response or is unreachable.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  /// The token is missing, expired, or was invalidated by a logout elsewhere.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException(${statusCode ?? '-'}): $message';
}

/// Thin HTTP client around the GradeUp REST API.
///
/// Each method maps to one endpoint and returns typed models, so providers can
/// stay free of JSON/HTTP details.
class ApiService {
  ApiService({http.Client? client, String? baseUrl, String? token})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl,
        _token = token;

  final http.Client _client;
  final String _baseUrl;

  /// DRF token. Set once the user logs in; every request then carries it.
  String? _token;

  String? get token => _token;
  set token(String? value) => _token = value;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Token $_token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = Uri.parse('$_baseUrl$path');
    if (query == null || query.isEmpty) return base;
    return base.replace(
      queryParameters: query.map((k, v) => MapEntry(k, '$v')),
    );
  }

  Future<dynamic> _get(String path, [Map<String, dynamic>? query]) async {
    final res = await _client
        .get(_uri(path, query), headers: _headers)
        .timeout(ApiConfig.timeout);
    return _decode(res, 'GET $path');
  }

  Future<dynamic> _post(String path, [Map<String, dynamic>? body]) async {
    final res = await _client
        .post(
          _uri(path),
          headers: _headers,
          body: jsonEncode(body ?? const {}),
        )
        .timeout(ApiConfig.timeout);
    return _decode(res, 'POST $path');
  }

  Future<dynamic> _patch(String path, Map<String, dynamic> body) async {
    final res = await _client
        .patch(_uri(path), headers: _headers, body: jsonEncode(body))
        .timeout(ApiConfig.timeout);
    return _decode(res, 'PATCH $path');
  }

  Future<void> _delete(String path) async {
    final res =
        await _client.delete(_uri(path), headers: _headers).timeout(ApiConfig.timeout);
    _decode(res, 'DELETE $path');
  }

  dynamic _decode(http.Response res, String label) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(utf8.decode(res.bodyBytes));
    }

    // Surface the server's own message ("Incorrect ID/username or password.")
    // rather than a raw JSON blob.
    String message = res.body;
    try {
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is Map && decoded['detail'] != null) {
        message = decoded['detail'].toString();
      }
    } catch (_) {
      // Not JSON — keep the raw body.
    }
    throw ApiException(message, res.statusCode);
  }

  List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) fromJson) {
    return (data as List)
        .map((e) => fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Map<String, dynamic> _map(dynamic data) => Map<String, dynamic>.from(data as Map);

  // --- Health --------------------------------------------------------------
  Future<bool> ping() async {
    final data = _map(await _get('/health/'));
    return data['status'] == 'ok';
  }

  // --- Auth ----------------------------------------------------------------

  /// Students sign in with their student ID (e.g. 011213045); staff with their
  /// username. Stores the returned token on this client.
  Future<({String token, AuthUser user})> login(
    String username,
    String password,
  ) async {
    final data = _map(await _post('/auth/login/', {
      'username': username,
      'password': password,
    }));
    final token = data['token'] as String;
    _token = token;
    return (token: token, user: AuthUser.fromJson(_map(data['user'])));
  }

  Future<AuthUser> me() async => AuthUser.fromJson(_map(await _get('/auth/me/')));

  /// Invalidates the token server-side, then forgets it locally.
  Future<void> logout() async {
    try {
      await _post('/auth/logout/');
    } finally {
      _token = null;
    }
  }

  // --- Profile -------------------------------------------------------------
  Future<StudentProfile> getProfile() async {
    return StudentProfile.fromJson(_map(await _get('/profile/')));
  }

  /// Partially updates the profile. Keys are the camelCase API field names,
  /// e.g. `{'name': 'Alex', 'currentGPA': 3.8}`.
  Future<StudentProfile> updateProfile(Map<String, dynamic> fields) async {
    return StudentProfile.fromJson(_map(await _patch('/profile/', fields)));
  }

  // --- Courses -------------------------------------------------------------
  Future<List<Course>> getCourses() async =>
      _list(await _get('/courses/'), Course.fromJson);

  Future<Course> createCourse(Course course) async =>
      Course.fromJson(_map(await _post('/courses/', course.toJson())));

  Future<Course> updateCourse(int id, Map<String, dynamic> fields) async =>
      Course.fromJson(_map(await _patch('/courses/$id/', fields)));

  Future<void> deleteCourse(int id) => _delete('/courses/$id/');

  // --- Assignments ---------------------------------------------------------
  Future<List<Assignment>> getAssignments() async =>
      _list(await _get('/assignments/'), Assignment.fromJson);

  Future<Assignment> createAssignment(Assignment assignment) async =>
      Assignment.fromJson(_map(await _post('/assignments/', assignment.toJson())));

  Future<Assignment> updateAssignment(int id, Map<String, dynamic> fields) async =>
      Assignment.fromJson(_map(await _patch('/assignments/$id/', fields)));

  Future<void> deleteAssignment(int id) => _delete('/assignments/$id/');

  // --- Moods ---------------------------------------------------------------
  Future<List<MoodEntry>> getMoods() async =>
      _list(await _get('/moods/'), MoodEntry.fromJson);

  Future<MoodEntry> createMood(
    String mood,
    String? notes, {
    List<String> tags = const [],
  }) async {
    final data = await _post('/moods/', {
      'mood': mood,
      'notes': notes,
      'tags': tags,
    });
    return MoodEntry.fromJson(_map(data));
  }

  // --- Resources -----------------------------------------------------------
  Future<List<Resource>> getResources({
    String? subject,
    String? search,
    bool? bookmarked,
    bool? downloaded,
    bool? recent,
  }) async {
    final query = <String, dynamic>{};
    if (subject != null && subject != 'All') query['subject'] = subject;
    if (search != null && search.isNotEmpty) query['search'] = search;
    if (bookmarked == true) query['bookmarked'] = 1;
    if (downloaded == true) query['downloaded'] = 1;
    if (recent == true) query['recent'] = 1;
    return _list(await _get('/resources/', query), Resource.fromJson);
  }

  Future<Resource> createResource(Resource resource) async =>
      Resource.fromJson(_map(await _post('/resources/', resource.toJson())));

  Future<void> deleteResource(int id) => _delete('/resources/$id/');

  /// Toggles the bookmark flag and returns the updated resource.
  Future<Resource> toggleBookmark(int id) async =>
      Resource.fromJson(_map(await _post('/resources/$id/bookmark/')));

  /// Toggles the downloaded flag and returns the updated resource.
  Future<Resource> toggleDownload(int id) async =>
      Resource.fromJson(_map(await _post('/resources/$id/download/')));

  /// Marks the resource as opened (feeds the Recent tab and activity feed).
  Future<Resource> openResource(int id) async =>
      Resource.fromJson(_map(await _post('/resources/$id/open/')));

  // --- Achievements --------------------------------------------------------
  Future<List<Achievement>> getAchievements() async =>
      _list(await _get('/achievements/'), Achievement.fromJson);

  // --- Weekly schedule -----------------------------------------------------
  Future<List<ScheduleItem>> getSchedule() async =>
      _list(await _get('/schedule/'), ScheduleItem.fromJson);

  // --- Activity feed -------------------------------------------------------
  Future<List<Activity>> getActivities({int limit = 10}) async =>
      _list(await _get('/activities/', {'limit': limit}), Activity.fromJson);

  // --- Semester history ----------------------------------------------------
  Future<List<SemesterRecord>> getSemesters() async =>
      _list(await _get('/semesters/'), SemesterRecord.fromJson);

  // --- Notifications -------------------------------------------------------
  Future<List<AppNotification>> getNotifications() async =>
      _list(await _get('/notifications/'), AppNotification.fromJson);

  Future<AppNotification> markNotificationRead(int id) async =>
      AppNotification.fromJson(_map(await _patch('/notifications/$id/', {'isRead': true})));

  Future<void> markAllNotificationsRead() async =>
      _post('/notifications/mark-all-read/');

  // --- Course catalogue ----------------------------------------------------
  /// The shared catalogue, used by the student's "add course" picker.
  Future<List<CatalogCourse>> getCatalog({String? department}) async => _list(
        await _get(
          '/catalog/',
          department != null ? {'department': department} : null,
        ),
        CatalogCourse.fromJson,
      );

  // --- Teacher -------------------------------------------------------------
  Future<List<TeacherCourse>> getTeacherCourses() async =>
      _list(await _get('/teacher/courses/'), TeacherCourse.fromJson);

  Future<List<RosterEntry>> getCourseRoster(int courseId) async =>
      _list(await _get('/teacher/courses/$courseId/students/'), RosterEntry.fromJson);

  /// Posts a grade against one enrolment. The student gets a notification.
  Future<RosterEntry> setGrade(int enrollmentId, String grade) async =>
      RosterEntry.fromJson(_map(
        await _patch('/teacher/enrollments/$enrollmentId/grade/', {'grade': grade}),
      ));

  // --- Chat ----------------------------------------------------------------
  Future<List<ChatMessage>> getChatMessages() async =>
      _list(await _get('/chat/messages/'), ChatMessage.fromJson);

  /// Sends [text] and returns the AI reply message.
  Future<ChatMessage> sendChatMessage(String text) async {
    final data = await _post('/chat/messages/', {'text': text});
    return ChatMessage.fromJson(_map(_map(data)['aiMessage']));
  }

  void dispose() => _client.close();
}
