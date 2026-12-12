import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/question_pack.dart';

/// Opens the share bottom sheet for [pack].
Future<void> showSharePackSheet(
  BuildContext context, {
  required QuestionPack pack,
  required List<String> friends,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SharePackSheet(pack: pack, friends: friends),
  );
}

/// Share code with a copy button, and a list of friends to send the pack to.
class SharePackSheet extends StatefulWidget {
  const SharePackSheet({super.key, required this.pack, required this.friends});

  final QuestionPack pack;
  final List<String> friends;

  @override
  State<SharePackSheet> createState() => _SharePackSheetState();
}

class _SharePackSheetState extends State<SharePackSheet> {
  // UI-only: which friends are ticked while the sheet is open.
  final Set<String> _selected = {};

  // Dummy code for packs never shared; replaced by the code `share()`
  // returns once packs are shared through Firestore.
  late final String _code =
      widget.pack.shareCode ??
      'QA-${widget.pack.id.toUpperCase().padRight(4, 'X').substring(0, 4)}';

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _code));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Code copied')));
  }

  void _send() {
    // Grab the messenger before closing the sheet (its context goes away).
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Pack shared with ${_selected.length} friend(s)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
        child: Center(
          // Keeps the sheet readable on tablets.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Share "${widget.pack.name}"',
                  style: context.textStyles.titleLarge,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing.md),
                Text(
                  'Share code',
                  style: context.textStyles.labelLarge,
                  textAlign: TextAlign.center,
                ),
                SelectableText(
                  _code,
                  style: context.textStyles.displaySmall?.copyWith(
                    color: context.colors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: spacing.sm),
                OutlinedButton.icon(
                  onPressed: _copyCode,
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy code'),
                ),
                SizedBox(height: spacing.lg),
                Text(
                  'Share with a friend',
                  style: context.textStyles.titleMedium,
                ),
                for (final friend in widget.friends)
                  CheckboxListTile(
                    value: _selected.contains(friend),
                    onChanged: (checked) => setState(
                      () => checked == true
                          ? _selected.add(friend)
                          : _selected.remove(friend),
                    ),
                    secondary: CircleAvatar(child: Text(friend[0])),
                    title: Text(friend),
                    contentPadding: EdgeInsets.zero,
                  ),
                SizedBox(height: spacing.sm),
                FilledButton.icon(
                  // Disabled until at least one friend is ticked.
                  onPressed: _selected.isEmpty ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Send'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
