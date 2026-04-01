import 'package:dio/dio.dart';
import '../models/task.dart';

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  // Change this to your machine's IP when running on a physical device.
  // Use 10.0.2.2 for Android Emulator, localhost for iOS Simulator / web.
  static const String _baseUrl = 'http://localhost:8000';

  final _dio = Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30), // includes the 2-sec server delay
    headers: {'Content-Type': 'application/json'},
  ));

  // ── Tasks ──────────────────────────────────────────────────────────────────

  Future<List<Task>> getTasks({String? search, String? status}) async {
    final resp = await _dio.get('/tasks', queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status != 'All') 'status': status,
    });
    final list = resp.data as List;
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Task> getTask(int id) async {
    final resp = await _dio.get('/tasks/$id');
    return Task.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<Task> createTask({
    required String title,
    required String description,
    required String dueDate,
    required String status,
    int? blockedBy,
  }) async {
    final resp = await _dio.post('/tasks', data: {
      'title': title,
      'description': description,
      'due_date': dueDate,
      'status': status,
      if (blockedBy != null) 'blocked_by': blockedBy,
    });
    return Task.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<Task> updateTask(
    int id, {
    String? title,
    String? description,
    String? dueDate,
    String? status,
    Object? blockedBy = _sentinel, // pass null explicitly to clear
  }) async {
    final body = <String, dynamic>{
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (dueDate != null) 'due_date': dueDate,
      if (status != null) 'status': status,
      if (blockedBy != _sentinel) 'blocked_by': blockedBy == _sentinel ? null : blockedBy,
    };
    final resp = await _dio.patch('/tasks/$id', data: body);
    return Task.fromJson(resp.data as Map<String, dynamic>);
  }

  Future<void> deleteTask(int id) => _dio.delete('/tasks/$id');
}

const _sentinel = Object();
