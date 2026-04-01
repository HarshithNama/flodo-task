import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/api_service.dart';

// ── Filter state ──────────────────────────────────────────────────────────────

class TaskFilter {
  final String search;
  final String status; // "All" | "To-Do" | "In Progress" | "Done"

  const TaskFilter({this.search = '', this.status = 'All'});

  TaskFilter copyWith({String? search, String? status}) =>
      TaskFilter(search: search ?? this.search, status: status ?? this.status);
}

final taskFilterProvider = StateProvider<TaskFilter>((ref) => const TaskFilter());

// ── Task list provider ─────────────────────────────────────────────────────────

final taskListProvider =
    AsyncNotifierProvider<TaskListNotifier, List<Task>>(TaskListNotifier.new);

class TaskListNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() => _fetch();

  Future<List<Task>> _fetch() {
    final filter = ref.watch(taskFilterProvider);
    return ApiService.instance.getTasks(
      search: filter.search.isEmpty ? null : filter.search,
      status: filter.status == 'All' ? null : filter.status,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<Task> createTask({
    required String title,
    required String description,
    required String dueDate,
    required String status,
    int? blockedBy,
  }) async {
    final task = await ApiService.instance.createTask(
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedBy: blockedBy,
    );
    await refresh();
    return task;
  }

  Future<Task> updateTask(
    int id, {
    String? title,
    String? description,
    String? dueDate,
    String? status,
    Object? blockedBy = _sentinel,
  }) async {
    final task = await ApiService.instance.updateTask(
      id,
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedBy: blockedBy,
    );
    await refresh();
    return task;
  }

  Future<void> deleteTask(int id) async {
    await ApiService.instance.deleteTask(id);
    await refresh();
  }
}

const _sentinel = Object();

// ── Search debounce notifier ──────────────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((ref) => '');
