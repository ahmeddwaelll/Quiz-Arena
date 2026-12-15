import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/question_pack.dart';

/// One pack in the list / grid: icon, name, description, chips and actions.
class PackCard extends StatelessWidget {
  const PackCard({
    super.key,
    required this.pack,
    required this.onPlay,
    required this.onShare,
    this.onEdit,
    this.onDelete,
  });

  final QuestionPack pack;

  /// null = can't be played yet (fewer than 5 questions).
  final VoidCallback? onPlay;

  /// null = sharing not allowed (guests); the menu hides the item.
  final VoidCallback? onShare;

  /// Only given for my own packs; the menu hides the item when null.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(categoryIcon(pack.category)),
                ),
                SizedBox(width: spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pack.name,
                        style: context.textStyles.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!pack.isMine)
                        Text(
                          'by ${pack.author}',
                          style: context.textStyles.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                // A guest's shared pack has no actions: no empty menu.
                if (onEdit != null || onShare != null || onDelete != null)
                  _PackMenu(
                    onEdit: onEdit,
                    onShare: onShare,
                    onDelete: onDelete,
                  ),
              ],
            ),
            SizedBox(height: spacing.sm),
            Text(
              pack.description,
              style: context.textStyles.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.xs,
              children: [
                Chip(
                  avatar: const Icon(Icons.help_outline_rounded),
                  label: Text('${pack.questionCount} questions'),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(pack.category),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            SizedBox(height: spacing.md),
            FilledButton.tonalIcon(
              onPressed: onPlay,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Play'),
            ),
            if (onPlay == null)
              Padding(
                padding: EdgeInsets.only(top: spacing.xs),
                child: Text(
                  'Add at least 5 questions to play',
                  style: context.textStyles.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum _PackAction { edit, share, delete }

/// The ⋮ menu. Edit and Delete only appear for my own packs.
class _PackMenu extends StatelessWidget {
  const _PackMenu({this.onEdit, this.onShare, this.onDelete});

  final VoidCallback? onEdit;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_PackAction>(
      tooltip: 'Pack options',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => switch (action) {
        _PackAction.edit => onEdit?.call(),
        _PackAction.share => onShare?.call(),
        _PackAction.delete => onDelete?.call(),
      },
      itemBuilder: (context) => [
        if (onEdit != null)
          const PopupMenuItem(
            value: _PackAction.edit,
            child: ListTile(
              leading: Icon(Icons.edit_rounded),
              title: Text('Edit'),
            ),
          ),
        if (onShare != null)
          const PopupMenuItem(
            value: _PackAction.share,
            child: ListTile(
              leading: Icon(Icons.share_rounded),
              title: Text('Share'),
            ),
          ),
        if (onDelete != null)
          PopupMenuItem(
            value: _PackAction.delete,
            child: ListTile(
              leading: Icon(Icons.delete_rounded, color: context.colors.error),
              title: Text(
                'Delete',
                style: context.textStyles.bodyLarge?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
