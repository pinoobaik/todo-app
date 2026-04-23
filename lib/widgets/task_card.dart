import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../theme.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = AppTheme.priorityColor(widget.task.priority);
    final isCompleted = widget.task.isCompleted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Slidable(
        key: ValueKey(widget.task.id),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.5,
          children: [
            SlidableAction(
              onPressed: (_) => widget.onEdit(),
              backgroundColor: AppTheme.secondary.withOpacity(0.15),
              foregroundColor: AppTheme.secondary,
              icon: Icons.edit_outlined,
              label: 'Edit',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
            ),
            SlidableAction(
              onPressed: (_) => widget.onDelete(),
              backgroundColor: AppTheme.error.withOpacity(0.15),
              foregroundColor: AppTheme.error,
              icon: Icons.delete_outline_rounded,
              label: 'Hapus',
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTapDown: (_) => _controller.forward(),
          onTapUp: (_) {
            _controller.reverse();
            widget.onToggle();
          },
          onTapCancel: () => _controller.reverse(),
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(18),
                border: Border(
                  left: BorderSide(
                    color: isCompleted
                        ? AppTheme.textMuted
                        : priorityColor,
                    width: 3,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Custom checkbox
                  GestureDetector(
                    onTap: widget.onToggle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? AppTheme.success.withOpacity(0.2)
                            : Colors.transparent,
                        border: Border.all(
                          color: isCompleted
                              ? AppTheme.success
                              : AppTheme.textMuted,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: isCompleted
                          ? const Icon(Icons.check_rounded,
                              size: 14, color: AppTheme.success)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Task content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          widget.task.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isCompleted
                                ? AppTheme.textMuted
                                : AppTheme.textPrimary,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: AppTheme.textMuted,
                          ),
                        ),

                        // Description
                        if (widget.task.description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.task.description!,
                            style: TextStyle(
                              fontSize: 13,
                              color: isCompleted
                                  ? AppTheme.textMuted
                                  : AppTheme.textSecondary,
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: AppTheme.textMuted,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],

                        const SizedBox(height: 10),

                        // Metadata row
                        Row(
                          children: [
                            // Priority badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: priorityColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                AppTheme.priorityLabel(widget.task.priority),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isCompleted
                                      ? AppTheme.textMuted
                                      : priorityColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Date
                            Icon(Icons.schedule_rounded,
                                size: 12, color: AppTheme.textMuted),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('d MMM, HH:mm', 'id')
                                  .format(widget.task.createdAt),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textMuted,
                              ),
                            ),

                            if (isCompleted && widget.task.completedAt != null)
                              ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.done_all_rounded,
                                  size: 12, color: AppTheme.success),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // More options
                  GestureDetector(
                    onTap: widget.onEdit,
                    child: const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.more_vert_rounded,
                          size: 20, color: AppTheme.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}