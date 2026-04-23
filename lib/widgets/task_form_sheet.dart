import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme.dart';

class TaskFormSheet extends StatefulWidget {
  final Task? task; // null = add mode, non-null = edit mode

  const TaskFormSheet({super.key, this.task});

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late int _selectedPriority;
  final _formKey = GlobalKey<FormState>();

  bool get isEditMode => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.task?.title ?? '');
    _descController =
        TextEditingController(text: widget.task?.description ?? '');
    _selectedPriority = widget.task?.priority ?? 1;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textMuted.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Header
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.task_alt_rounded,
                      color: AppTheme.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  isEditMode ? 'Edit Tugas' : 'Tugas Baru',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Title field
            TextFormField(
              controller: _titleController,
              autofocus: true,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Judul tidak boleh kosong' : null,
              decoration: const InputDecoration(
                hintText: 'Apa yang perlu dikerjakan?',
                prefixIcon: Icon(Icons.edit_note_rounded,
                    color: AppTheme.textMuted, size: 22),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),

            // Description field
            TextFormField(
              controller: _descController,
              style: const TextStyle(color: AppTheme.textPrimary),
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Tambahkan catatan... (opsional)',
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 48),
                  child: Icon(Icons.notes_rounded,
                      color: AppTheme.textMuted, size: 22),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Priority selector
            const Text(
              'Prioritas',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _PriorityChip(
                  label: 'Rendah',
                  value: 0,
                  color: AppTheme.priorityLow,
                  icon: Icons.arrow_downward_rounded,
                  selected: _selectedPriority == 0,
                  onTap: () => setState(() => _selectedPriority = 0),
                ),
                const SizedBox(width: 8),
                _PriorityChip(
                  label: 'Sedang',
                  value: 1,
                  color: AppTheme.priorityMedium,
                  icon: Icons.remove_rounded,
                  selected: _selectedPriority == 1,
                  onTap: () => setState(() => _selectedPriority = 1),
                ),
                const SizedBox(width: 8),
                _PriorityChip(
                  label: 'Tinggi',
                  value: 2,
                  color: AppTheme.priorityHigh,
                  icon: Icons.arrow_upward_rounded,
                  selected: _selectedPriority == 2,
                  onTap: () => setState(() => _selectedPriority = 2),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: AppTheme.divider),
                      ),
                    ),
                    child: const Text('Batal',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isEditMode
                              ? Icons.save_rounded
                              : Icons.add_task_rounded,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEditMode ? 'Simpan Perubahan' : 'Tambah Tugas',
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(context, {
      'title': _titleController.text,
      'description': _descController.text,
      'priority': _selectedPriority,
    });
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.18) : AppTheme.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : AppTheme.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: selected ? color : AppTheme.textMuted),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? color : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}