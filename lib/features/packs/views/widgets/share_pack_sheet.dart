import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/question_pack.dart';
import '../../repositories/pack_repository.dart';

/// Opens the share bottom sheet for [pack]. [onShare] shares it with the
/// typed nicknames and returns the share code.
Future<void> showSharePackSheet(
  BuildContext context, {
  required QuestionPack pack,
  required Future<String> Function(List<String> nicknames) onShare,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SharePackSheet(pack: pack, onShare: onShare),
  );
}

/// Friends' nicknames typed as chips, a Share button, and the share code.
class SharePackSheet extends StatefulWidget {
  const SharePackSheet({super.key, required this.pack, required this.onShare});

  final QuestionPack pack;
  final Future<String> Function(List<String> nicknames) onShare;

  @override
  State<SharePackSheet> createState() => _SharePackSheetState();
}

class _SharePackSheetState extends State<SharePackSheet> {
  final _input = TextEditingController();
  final List<String> _nicknames = [];

  // null until the pack has been shared once.
  late String? _code = widget.pack.shareCode;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _addNickname() {
    final name = _input.text.trim();
    final known = _nicknames.any((n) => n.toLowerCase() == name.toLowerCase());
    if (name.isNotEmpty && !known) setState(() => _nicknames.add(name));
    _input.clear();
  }

  Future<void> _share() async {
    _addNickname(); // a name typed but not yet turned into a chip
    if (_nicknames.isEmpty) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final code = await widget.onShare(List.of(_nicknames));
      if (!mounted) return;
      setState(() {
        _code = code;
        _nicknames.clear();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pack shared')));
    } on PackException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _code!));
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Code copied')));
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final code = _code;

    return SafeArea(
      child: SingleChildScrollView(
        // Keeps the text field above the keyboard.
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          0,
          spacing.lg,
          spacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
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
                if (code != null) ...[
                  Text(
                    'Share code',
                    style: context.textStyles.labelLarge,
                    textAlign: TextAlign.center,
                  ),
                  SelectableText(
                    code,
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
                ],
                TextField(
                  controller: _input,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: "Friend's nickname",
                    prefixIcon: const Icon(Icons.person_add_rounded),
                    suffixIcon: IconButton(
                      tooltip: 'Add friend',
                      icon: const Icon(Icons.add_rounded),
                      onPressed: _addNickname,
                    ),
                  ),
                  onSubmitted: (_) => _addNickname(),
                ),
                SizedBox(height: spacing.sm),
                Wrap(
                  spacing: spacing.sm,
                  runSpacing: spacing.xs,
                  children: [
                    for (final name in _nicknames)
                      InputChip(
                        label: Text(name),
                        onDeleted: () =>
                            setState(() => _nicknames.remove(name)),
                      ),
                  ],
                ),
                if (_error != null)
                  Padding(
                    padding: EdgeInsets.only(top: spacing.sm),
                    child: Text(
                      _error!,
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ),
                SizedBox(height: spacing.md),
                FilledButton.icon(
                  onPressed: _sending ? null : _share,
                  icon: _sending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(code == null ? 'Share' : 'Share with more'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
