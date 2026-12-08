import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/pack_editor_view_model.dart';

/// A question in the editor's list: number, text and a ✓ / ⚠ status.
class QuestionTile extends StatelessWidget {
  const QuestionTile({
    super.key,
    required this.index,
    required this.question,
    required this.selected,
    required this.onTap,
    required this.onDelete,
  });

  final int index;
  final DraftQuestion question;

  /// Highlighted in the wide layout when its form is open on the right.
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final complete = question.isComplete;
    final text = question.text.trim();

    return Card(
      color: selected ? colors.secondaryContainer : null,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(child: Text('${index + 1}')),
        title: Text(
          text.isEmpty ? 'Untitled question' : text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(complete ? 'Ready' : 'Missing something'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              complete ? Icons.check_circle_rounded : Icons.warning_rounded,
              color: complete
                  ? context.gameColors.correct
                  : context.gameColors.timerWarning,
              semanticLabel: complete ? 'Complete' : 'Incomplete',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Delete question',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
