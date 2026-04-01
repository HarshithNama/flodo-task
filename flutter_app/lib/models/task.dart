class Task {
  final int id;
  final String title;
  final String description;
  final String dueDate;       // "YYYY-MM-DD"
  final String status;        // "To-Do" | "In Progress" | "Done"
  final int? blockedBy;       // nullable task id
  final int sortOrder;
  final String createdAt;
  final String updatedAt;
  final bool isBlocked;       // computed by server

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedBy,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    required this.isBlocked,
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as int,
        title: j['title'] as String,
        description: j['description'] as String? ?? '',
        dueDate: j['due_date'] as String,
        status: j['status'] as String,
        blockedBy: j['blocked_by'] as int?,
        sortOrder: j['sort_order'] as int? ?? 0,
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        isBlocked: j['is_blocked'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'due_date': dueDate,
        'status': status,
        'blocked_by': blockedBy,
        'sort_order': sortOrder,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'is_blocked': isBlocked,
      };

  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? dueDate,
    String? status,
    Object? blockedBy = _sentinel,
    int? sortOrder,
    String? createdAt,
    String? updatedAt,
    bool? isBlocked,
  }) =>
      Task(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        dueDate: dueDate ?? this.dueDate,
        status: status ?? this.status,
        blockedBy: blockedBy == _sentinel ? this.blockedBy : blockedBy as int?,
        sortOrder: sortOrder ?? this.sortOrder,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        isBlocked: isBlocked ?? this.isBlocked,
      );
}

const _sentinel = Object();
