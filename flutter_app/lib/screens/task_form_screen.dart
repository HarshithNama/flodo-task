import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../services/api_service.dart';
import '../services/draft_service.dart';
import '../theme/app_theme.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final int? editTaskId;

  const TaskFormScreen({super.key, this.editTaskId});

  bool get isEditing => editTaskId != null;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  DateTime? _dueDate;
  String _status = 'To-Do';
  int? _blockedBy;
  bool _isSaving = false;
  bool _loadingExisting = false;

  List<Task> _allTasks = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  Future<void> _init() async {
    // Load all tasks for "Blocked By" dropdown — don't let failure block edit
    try {
      final tasks = await ApiService.instance.getTasks();
      if (!mounted) return;
      setState(() => _allTasks = tasks);
    } catch (_) {
      // Dropdown will just be empty if tasks can't load
    }

    if (widget.isEditing) {
      await _loadExisting();
    } else {
      await _loadDraft();
    }

    if (!mounted) return;
    _titleCtrl.addListener(_saveDraft);
    _descCtrl.addListener(_saveDraft);
  }

  Future<void> _loadExisting() async {
    setState(() => _loadingExisting = true);
    try {
      final task = await ApiService.instance.getTask(widget.editTaskId!);
      if (!mounted) return;
      _titleCtrl.text = task.title;
      _descCtrl.text = task.description;
      setState(() {
        _dueDate = DateTime.tryParse(task.dueDate);
        _status = task.status;
        _blockedBy = task.blockedBy;
        _loadingExisting = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _loadingExisting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load task: $e'),
            backgroundColor: const Color(0xFFFF4757),
          ),
        );
      }
    }
  }

  Future<void> _loadDraft() async {
    final draft = await DraftService.instance.loadDraft();
    if (draft == null || !mounted) return;
    _titleCtrl.text = draft['title'] ?? '';
    _descCtrl.text = draft['description'] ?? '';
    if (draft['dueDate'] != null) {
      _dueDate = DateTime.tryParse(draft['dueDate'] as String);
    }
    _status = draft['status'] ?? 'To-Do';
    _blockedBy = draft['blockedBy'] as int?;
    setState(() {});
  }

  void _saveDraft() {
    if (widget.isEditing) return;
    DraftService.instance.saveDraft({
      'title': _titleCtrl.text,
      'description': _descCtrl.text,
      'dueDate': _dueDate?.toIso8601String(),
      'status': _status,
      'blockedBy': _blockedBy,
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && !widget.isEditing) {
      _saveDraft();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: kAccentIndigo,
              onPrimary: Colors.white,
              surface: kBgCard,
              onSurface: kTextPrimary,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: kBgCard,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
      _saveDraft();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.calendar_today_rounded,
                  color: kAccentOrange, size: 18),
              SizedBox(width: 8),
              Text('Please pick a due date'),
            ],
          ),
          backgroundColor: kBgCard,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    setState(() => _isSaving = true);

    try {
      final dueDateStr = DateFormat('yyyy-MM-dd').format(_dueDate!);

      if (widget.isEditing) {
        await ref.read(taskListProvider.notifier).updateTask(
              widget.editTaskId!,
              title: _titleCtrl.text.trim(),
              description: _descCtrl.text.trim(),
              dueDate: dueDateStr,
              status: _status,
              blockedBy: _blockedBy,
            );
      } else {
        await ref.read(taskListProvider.notifier).createTask(
              title: _titleCtrl.text.trim(),
              description: _descCtrl.text.trim(),
              dueDate: dueDateStr,
              status: _status,
              blockedBy: _blockedBy,
            );
        await DraftService.instance.clearDraft();
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: const Color(0xFFFF4757),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEditing ? 'Edit Task' : 'New Task';
    final subtitle =
        widget.isEditing ? 'Update task details' : 'Create something awesome';

    return Scaffold(
      backgroundColor: kBgDark,
      body: Stack(
        children: [
          // Background orbs
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    kAccentIndigo.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -60,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    kAccentPurple.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Custom app bar
                _buildAppBar(context, title, subtitle),

                // Form content
                Expanded(
                  child: _loadingExisting
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: kAccentIndigo,
                                backgroundColor:
                                    kAccentIndigo.withOpacity(0.1),
                              ),
                              const Gap(16),
                              const Text(
                                'Loading task…',
                                style: TextStyle(
                                    color: kTextMuted, fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                // Title
                                _buildSectionLabel('TITLE', Icons.edit_rounded),
                                const Gap(8),
                                _buildTextField(
                                  controller: _titleCtrl,
                                  hint: 'What needs to be done?',
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Title is required'
                                          : null,
                                ),

                                const Gap(24),

                                // Description
                                _buildSectionLabel(
                                        'DESCRIPTION', Icons.notes_rounded),
                                const Gap(8),
                                _buildTextField(
                                  controller: _descCtrl,
                                  hint: 'Add more details…',
                                  maxLines: 3,
                                ),

                                const Gap(24),

                                // Due date
                                _buildSectionLabel(
                                        'DUE DATE', Icons.calendar_month_rounded),
                                const Gap(8),
                                _buildDatePicker(),

                                const Gap(24),

                                // Status
                                _buildSectionLabel(
                                        'STATUS', Icons.flag_rounded),
                                const Gap(8),
                                _buildStatusSelector(),

                                const Gap(24),

                                // Blocked By
                                _buildSectionLabel(
                                    'BLOCKED BY', Icons.link_rounded),
                                const Gap(4),
                                const Text(
                                  'Optional — select a task that must be completed first',
                                  style: TextStyle(
                                      color: kTextMuted, fontSize: 12),
                                ),
                                const Gap(8),
                                _buildBlockedByDropdown(),

                                const Gap(36),

                                // Save button
                                _buildSaveButton(),

                                if (_isSaving) ...[
                                  const Gap(16),
                                  Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: kAccentIndigo,
                                            backgroundColor: kAccentIndigo
                                                .withOpacity(0.1),
                                          ),
                                        ),
                                        const Gap(8),
                                        const Text(
                                          'Saving… (this takes ~2 seconds)',
                                          style: TextStyle(
                                            color: kTextMuted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Custom App Bar ─────────────────────────────────────────────────────────

  Widget _buildAppBar(
      BuildContext context, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
      child: Row(
        children: [
          // Close button
          Container(
            margin: const EdgeInsets.only(left: 8),
            decoration: glassDecoration(radius: 12),
            child: IconButton(
              icon: const Icon(Icons.close_rounded,
                  color: kTextSecondary, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) =>
                      kGradientPrimary.createShader(bounds),
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .copyWith(color: Colors.white),
                  ),
                ),
                Text(subtitle,
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Section Label ──────────────────────────────────────────────────────────

  Widget _buildSectionLabel(String text, IconData icon) {
    return Row(
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              kGradientPrimary.createShader(bounds),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        const Gap(8),
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ],
    );
  }

  // ── Text Field ─────────────────────────────────────────────────────────────

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(color: kTextPrimary, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: kTextMuted),
        filled: true,
        fillColor: kBgCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kAccentIndigo, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kAccentPink),
        ),
      ),
      validator: validator,
    );
  }

  // ── Date Picker ────────────────────────────────────────────────────────────

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: kBgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _dueDate != null
                ? kAccentIndigo.withOpacity(0.3)
                : kBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (_dueDate != null ? kAccentCyan : kTextMuted)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                size: 16,
                color: _dueDate != null ? kAccentCyan : kTextMuted,
              ),
            ),
            const Gap(12),
            Text(
              _dueDate != null
                  ? DateFormat('EEEE, d MMM yyyy').format(_dueDate!)
                  : 'Select a date',
              style: TextStyle(
                color: _dueDate != null ? kTextPrimary : kTextMuted,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: _dueDate != null ? kAccentCyan : kTextMuted,
            ),
          ],
        ),
      ),
    );
  }

  // ── Status Selector ────────────────────────────────────────────────────────

  Widget _buildStatusSelector() {
    final statuses = ['To-Do', 'In Progress', 'Done'];
    return Row(
      children: statuses.map((s) {
        final isSelected = _status == s;
        final color = statusColors[s]!;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() => _status = s);
              _saveDraft();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: EdgeInsets.only(
                right: s != statuses.last ? 8 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withOpacity(0.12)
                    : kBgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? color.withOpacity(0.4)
                      : kBorder,
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Icon(
                    statusIcons[s],
                    color: isSelected ? color : kTextMuted,
                    size: 20,
                  ),
                  const Gap(6),
                  Text(
                    s,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? color : kTextMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Blocked By Dropdown ────────────────────────────────────────────────────

  Widget _buildBlockedByDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: DropdownButtonFormField<int?>(
        value: _blockedBy,
        dropdownColor: kBgCard,
        decoration: const InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        ),
        borderRadius: BorderRadius.circular(14),
        style: const TextStyle(color: kTextPrimary, fontSize: 14),
        hint: const Text('None',
            style: TextStyle(color: kTextMuted)),
        items: [
          const DropdownMenuItem<int?>(
            value: null,
            child: Text('None',
                style: TextStyle(color: kTextSecondary)),
          ),
          ..._allTasks
              .where((t) => t.id != widget.editTaskId)
              .map(
                (t) => DropdownMenuItem<int?>(
                  value: t.id,
                  child: Text(
                    t.title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: kTextPrimary),
                  ),
                ),
              ),
        ],
        onChanged: (v) {
          setState(() => _blockedBy = v);
          _saveDraft();
        },
      ),
    );
  }

  // ── Save Button ────────────────────────────────────────────────────────────

  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _isSaving ? null : _submit,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: _isSaving
              ? LinearGradient(colors: [
                  kAccentIndigo.withOpacity(0.3),
                  kAccentPurple.withOpacity(0.3)
                ])
              : kGradientPrimary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _isSaving
              ? null
              : [
                  BoxShadow(
                    color: kAccentIndigo.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Center(
          child: _isSaving
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.isEditing
                          ? Icons.save_rounded
                          : Icons.add_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const Gap(8),
                    Text(
                      widget.isEditing ? 'Save Changes' : 'Create Task',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
