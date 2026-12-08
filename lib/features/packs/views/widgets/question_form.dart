import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/pack_editor_view_model.dart';

/// Edits one question: its text, four options (A–D) and the correct one.
class QuestionForm extends StatelessWidget {
  const QuestionForm({super.key, required this.index});

  /// Position of the question in the view-model's list.
  final int index;

  static const _letters = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PackEditorViewModel>();
    final question = vm.questions[index];
    final spacing = context.spacing;
    final correctColor = context.gameColors.correct;

    // Keys use the question's id (never reused), so when the form switches
    // to another question the fields are rebuilt with that question's text
    // instead of keeping the old one.
    final id = question.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Question ${index + 1}', style: context.textStyles.titleLarge),
        SizedBox(height: spacing.md),
        TextFormField(
          key: ValueKey('q$id-text'),
          initialValue: question.text,
          onChanged: (value) => vm.setQuestionText(index, value),
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Question text',
            alignLabelWithHint: true,
          ),
        ),
        SizedBox(height: spacing.md),
        Text(
          'Fill all four options and pick the correct one.',
          style: context.textStyles.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: spacing.sm),
        // The radio buttons on the left mark the one correct answer.
        RadioGroup<int>(
          groupValue: question.correctIndex,
          onChanged: (option) {
            if (option != null) vm.setCorrect(index, option);
          },
          child: Column(
            children: [
              for (var o = 0; o < 4; o++)
                Padding(
                  padding: EdgeInsets.only(bottom: spacing.sm),
                  child: Row(
                    children: [
                      Radio<int>(value: o),
                      Expanded(
                        child: _OptionField(
                          key: ValueKey('q$id-opt$o'),
                          letter: _letters[o],
                          initialValue: question.options[o],
                          isCorrect: question.correctIndex == o,
                          correctColor: correctColor,
                          onChanged: (value) => vm.setOption(index, o, value),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One answer option. The correct one gets a green border and a ✓.
class _OptionField extends StatelessWidget {
  const _OptionField({
    super.key,
    required this.letter,
    required this.initialValue,
    required this.isCorrect,
    required this.correctColor,
    required this.onChanged,
  });

  final String letter;
  final String initialValue;
  final bool isCorrect;
  final Color correctColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.spacing.radius);
    final correctBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: correctColor, width: 2),
    );

    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: 'Option $letter',
        prefixIcon: CircleAvatar(
          radius: context.spacing.md,
          child: Text(letter),
        ),
        // Only override the borders for the correct option; the others
        // use the theme's default border.
        enabledBorder: isCorrect ? correctBorder : null,
        focusedBorder: isCorrect ? correctBorder : null,
        suffixIcon: isCorrect
            ? Icon(
                Icons.check_rounded,
                color: correctColor,
                semanticLabel: 'Correct answer',
              )
            : null,
      ),
    );
  }
}
