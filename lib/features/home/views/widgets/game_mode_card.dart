import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class GameModeCard extends StatelessWidget {
  const GameModeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(context.spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: context.spacing.lg,
                backgroundColor: context.colors.primaryContainer,
                child: Icon(icon, color: context.colors.onPrimaryContainer),
              ),
              SizedBox(height: context.spacing.sm),
              Text(title, style: context.textStyles.titleMedium),
              SizedBox(height: context.spacing.xs),
              Text(
                subtitle,
                style: context.textStyles.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}