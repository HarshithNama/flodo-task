import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final String searchQuery;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<String> onStatusChanged;

  const TaskCard({
    super.key,
    required this.task,
    required this.searchQuery,
    required this.onTap,
    required this.onDelete,
    required this.onStatusChanged,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final blocked = widget.task.isBlocked;
    final color = statusColors[widget.task.status] ?? Colors.grey;
    final glowColor = statusGlowColors[widget.task.status] ?? Colors.transparent;

    return Animate(
      effects: const [
        FadeEffect(duration: Duration(milliseconds: 400)),
        SlideEffect(
          begin: Offset(0, 0.08),
          end: Offset.zero,
          duration: Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        ),
      ],
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: blocked ? 0.40 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: kBgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: blocked ? kBorder : color.withOpacity(0.15),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: blocked ? Colors.transparent : glowColor,
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // Left accent strip
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 4,
                        decoration: BoxDecoration(
                          gradient: statusGradients[widget.task.status],
                        ),
                      ),
                    ),

                    // Content
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: blocked ? null : widget.onTap,
                        splashColor: color.withOpacity(0.08),
                        highlightColor: color.withOpacity(0.04),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ── Title row ──
                              Row(
                                children: [
                                  // Status icon with glow
                                  _StatusIconButton(
                                    status: widget.task.status,
                                    blocked: blocked,
                                    onTap: blocked
                                        ? null
                                        : () =>
                                            _showStatusPicker(context),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _HighlightText(
                                      text: widget.task.title,
                                      highlight: widget.searchQuery,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                                widget.task.status == 'Done'
                                                    ? TextDecoration
                                                        .lineThrough
                                                    : null,
                                            decorationColor: kTextMuted,
                                            color:
                                                widget.task.status == 'Done'
                                                    ? kTextMuted
                                                    : kTextPrimary,
                                          ),
                                    ),
                                  ),
                                  // Delete
                                  _GlassIconButton(
                                    icon: Icons.delete_outline_rounded,
                                    onTap: () => _confirmDelete(context),
                                    color: kAccentPink.withOpacity(0.7),
                                  ),
                                ],
                              ),

                              // ── Description ──
                              if (widget.task.description.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.only(left: 44),
                                  child: Text(
                                    widget.task.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(
                                          color: kTextMuted,
                                          height: 1.4,
                                        ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 12),

                              // ── Footer row ──
                              Padding(
                                padding: const EdgeInsets.only(left: 44),
                                child: Row(
                                  children: [
                                    // Due date chip
                                    _DueDateChip(
                                      dateStr: widget.task.dueDate,
                                      isDone: widget.task.status == 'Done',
                                    ),
                                    const SizedBox(width: 8),
                                    // Status chip
                                    _GradientStatusChip(
                                        status: widget.task.status),
                                    const Spacer(),
                                    // Blocked badge
                                    if (blocked) const _BlockedBadge(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusPicker(BuildContext context) {
    final statuses = ['To-Do', 'In Progress', 'Done'];
    showModalBottomSheet(
      context: context,
      backgroundColor: kBgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: kBorderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Update Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Choose a new status for this task',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ...statuses.map(
              (s) {
                final isSelected = widget.task.status == s;
                final sColor = statusColors[s]!;
                return Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? sColor.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          isSelected ? sColor.withOpacity(0.3) : kBorder,
                    ),
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    leading: Icon(statusIcons[s], color: sColor),
                    title: Text(
                      s,
                      style: TextStyle(
                        color: isSelected ? sColor : kTextPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_rounded,
                            size: 20, color: sColor)
                        : null,
                    onTap: () {
                      Navigator.pop(context);
                      widget.onStatusChanged(s);
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kBgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: kAccentPink.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: kAccentPink, size: 22),
            ),
            const SizedBox(width: 12),
            const Text('Delete Task'),
          ],
        ),
        content: Text(
          'Delete "${widget.task.title}"?\nThis action cannot be undone.',
          style: const TextStyle(color: kTextSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Cancel', style: TextStyle(color: kTextMuted)),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF4757), Color(0xFFFF6B9D)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  Navigator.pop(context);
                  widget.onDelete();
                },
                child: const Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status Icon with Glow ────────────────────────────────────────────────────

class _StatusIconButton extends StatelessWidget {
  final String status;
  final bool blocked;
  final VoidCallback? onTap;

  const _StatusIconButton({
    required this.status,
    required this.blocked,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = statusColors[status] ?? Colors.grey;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          boxShadow: blocked
              ? null
              : [
                  BoxShadow(
                    color: color.withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Icon(
          statusIcons[status],
          color: color,
          size: 18,
        ),
      ),
    );
  }
}

// ── Glass Icon Button ────────────────────────────────────────────────────────

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}

// ── Gradient Status Chip ─────────────────────────────────────────────────────

class _GradientStatusChip extends StatelessWidget {
  final String status;
  const _GradientStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = statusColors[status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ── Due Date Chip ────────────────────────────────────────────────────────────

class _DueDateChip extends StatelessWidget {
  final String dateStr;
  final bool isDone;
  const _DueDateChip({required this.dateStr, required this.isDone});

  @override
  Widget build(BuildContext context) {
    final color = _dueDateColor();
    final label = _smartDate();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _smartDate() {
    try {
      final due = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final dueDay = DateTime(due.year, due.month, due.day);
      final diff = dueDay.difference(today).inDays;
      if (diff == 0) return 'Today';
      if (diff == 1) return 'Tomorrow';
      if (diff == -1) return 'Yesterday';
      if (diff < -1) return '${-diff}d overdue';
      if (diff <= 7) return 'In $diff days';
      return dateStr;
    } catch (_) {
      return dateStr;
    }
  }

  Color _dueDateColor() {
    if (isDone) return kTextMuted;
    try {
      final due = DateTime.parse(dateStr);
      final now = DateTime.now();
      if (due.isBefore(now)) return const Color(0xFFFF4757);
      if (due.difference(now).inDays <= 2) return kAccentOrange;
    } catch (_) {}
    return kTextMuted;
  }
}

// ── Blocked Badge ────────────────────────────────────────────────────────────

class _BlockedBadge extends StatelessWidget {
  const _BlockedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            kAccentOrange.withOpacity(0.15),
            kAccentPink.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kAccentOrange.withOpacity(0.3)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline_rounded,
              size: 11, color: kAccentOrange),
          SizedBox(width: 4),
          Text(
            'Blocked',
            style: TextStyle(
              fontSize: 11,
              color: kAccentOrange,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Highlighted text ─────────────────────────────────────────────────────────

class _HighlightText extends StatelessWidget {
  final String text;
  final String highlight;
  final TextStyle style;

  const _HighlightText(
      {required this.text, required this.highlight, required this.style});

  @override
  Widget build(BuildContext context) {
    if (highlight.isEmpty) return Text(text, style: style);

    final lower = text.toLowerCase();
    final lowerHl = highlight.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lower.indexOf(lowerHl, start);
      if (idx == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx)));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + highlight.length),
        style: style.copyWith(
          backgroundColor: kAccentIndigo.withOpacity(0.25),
          color: kAccentCyan,
          fontWeight: FontWeight.w800,
        ),
      ));
      start = idx + highlight.length;
    }

    return RichText(
      text: TextSpan(style: style, children: spans),
      overflow: TextOverflow.ellipsis,
    );
  }
}
