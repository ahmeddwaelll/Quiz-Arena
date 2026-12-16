import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../models/question_pack.dart';
import '../repositories/pack_repository.dart';
import '../viewmodels/pack_editor_view_model.dart';
import 'widgets/question_form.dart';
import 'widgets/question_tile.dart';

/// Create a new pack, or edit [pack] when it is given.
class PackEditorPage extends StatelessWidget {
  const PackEditorPage({super.key, this.pack});

  final QuestionPack? pack;

  @override
  Widget build(BuildContext context) {
    // Provided above the layout switch, so rotating keeps everything typed.
    return ChangeNotifierProvider(
      create: (context) =>
          PackEditorViewModel(context.read<PackRepository>(), pack)..load(),
      child: const _PackEditorView(),
    );
  }
}

class _PackEditorView extends StatelessWidget {
  const _PackEditorView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PackEditorViewModel>();

    // Blocks leaving (back button, gesture, close icon) while there are
    // unsaved changes, and asks first.
    return PopScope(
      canPop: !vm.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard(context) && context.mounted) {
          // Navigator.pop skips PopScope, so this really leaves.
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(vm.isEditing ? 'Edit pack' : 'New pack'),
          actions: [
            TextButton(
              onPressed: vm.saving || vm.loading
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final saved = await vm.save();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(saved ? 'Pack saved' : vm.error!),
                        ),
                      );
                      if (saved && context.mounted) {
                        Navigator.of(context).pop(); // skips PopScope: saved
                      }
                    },
              child: const Text('Save'),
            ),
          ],
        ),
        body: vm.loading
            ? const Center(child: CircularProgressIndicator())
            : const ResponsiveLayout(phone: _PhoneBody(), wide: _WideBody()),
      ),
    );
  }
}

Future<bool> _confirmDiscard(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Discard changes?'),
      content: const Text('Your changes to this pack will be lost.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Keep editing'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Discard'),
        ),
      ],
    ),
  );
  return discard ?? false;
}

/// Phone: details and question list; a question opens in a bottom sheet.
class _PhoneBody extends StatelessWidget {
  const _PhoneBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.read<PackEditorViewModel>();
    return _DetailsAndQuestions(
      onAdd: () => _openQuestionSheet(context, vm.addQuestion()),
      onOpen: (index) {
        vm.selectQuestion(index);
        _openQuestionSheet(context, index);
      },
    );
  }

  void _openQuestionSheet(BuildContext context, int index) {
    final vm = context.read<PackEditorViewModel>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      // The sheet is a new route, so the view-model is handed over to it.
      builder: (_) => ChangeNotifierProvider.value(
        value: vm,
        child: _QuestionSheet(index: index),
      ),
    );
  }
}

class _QuestionSheet extends StatelessWidget {
  const _QuestionSheet({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Padding(
      // Moves the form up above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QuestionForm(index: index),
            SizedBox(height: spacing.md),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wide: master–detail. List on the left, the selected question's form on
/// the right, always visible.
class _WideBody extends StatelessWidget {
  const _WideBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PackEditorViewModel>();
    final spacing = context.spacing;
    final selected = vm.selectedQuestionIndex;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: _DetailsAndQuestions(
            onAdd: vm.addQuestion,
            onOpen: vm.selectQuestion,
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 3,
          child: selected == null
              ? EmptyState(
                  icon: Icons.edit_note_rounded,
                  title: 'No question selected',
                  message: 'Pick a question on the left, or add a new one.',
                  actionLabel: 'Add question',
                  onAction: vm.addQuestion,
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.all(spacing.lg),
                  child: QuestionForm(index: selected),
                ),
        ),
      ],
    );
  }
}

/// Pack details card + "Questions (n)" header + the question list.
/// Used by both layouts.
class _DetailsAndQuestions extends StatelessWidget {
  const _DetailsAndQuestions({required this.onAdd, required this.onOpen});

  final VoidCallback onAdd;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PackEditorViewModel>();
    final spacing = context.spacing;

    return ListView(
      padding: EdgeInsets.all(spacing.md),
      children: [
        const _PackDetailsCard(),
        SizedBox(height: spacing.md),
        SectionHeader(
          title: 'Questions (${vm.questions.length})',
          actionLabel: 'Add question',
          onAction: onAdd,
        ),
        if (vm.questions.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.lg),
            child: Text(
              'No questions yet. Tap "Add question" to write the first one.',
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        for (var i = 0; i < vm.questions.length; i++)
          QuestionTile(
            key: ValueKey(vm.questions[i].id),
            index: i,
            question: vm.questions[i],
            selected: context.isWide && vm.selectedQuestionIndex == i,
            onTap: () => onOpen(i),
            onDelete: () => _confirmDeleteQuestion(context, vm, i),
          ),
      ],
    );
  }
}

Future<void> _confirmDeleteQuestion(
  BuildContext context,
  PackEditorViewModel vm,
  int index,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Delete question ${index + 1}?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed == true) vm.removeQuestion(index);
}

/// Name, description and category of the pack.
class _PackDetailsCard extends StatelessWidget {
  const _PackDetailsCard();

  @override
  Widget build(BuildContext context) {
    // read, not watch: the fields keep their own text after the first build
    // (initialValue), so they don't need to rebuild on every keystroke.
    final vm = context.read<PackEditorViewModel>();
    final spacing = context.spacing;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pack details', style: context.textStyles.titleMedium),
            SizedBox(height: spacing.md),
            TextFormField(
              initialValue: vm.name,
              onChanged: vm.setName,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.title_rounded),
              ),
            ),
            SizedBox(height: spacing.md),
            TextFormField(
              initialValue: vm.description,
              onChanged: vm.setDescription,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
            ),
            SizedBox(height: spacing.md),
            DropdownMenu<String>(
              initialSelection: vm.category,
              onSelected: (value) {
                if (value != null) vm.setCategory(value);
              },
              label: const Text('Category'),
              leadingIcon: const Icon(Icons.category_rounded),
              expandedInsets: EdgeInsets.zero, // full width
              dropdownMenuEntries: [
                for (final category in packCategories)
                  DropdownMenuEntry(
                    value: category,
                    label: category,
                    leadingIcon: Icon(categoryIcon(category)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
