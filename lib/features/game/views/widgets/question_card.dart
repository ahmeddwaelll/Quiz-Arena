import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/question.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({super.key, required this.question});

  final Question question;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(context.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: context.spacing.sm,
              children: [
                Chip(label: Text(question.category)),
                Chip(label: Text(question.difficulty)),
              ],
            ),
            SizedBox(height: context.spacing.md),
            Text(
              question.text,
              style: context.textStyles.titleLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
