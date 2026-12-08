import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

(Color, Color) _avatarColors(ColorScheme c, int index) => switch (index % 4) {
  0 => (c.primaryContainer, c.onPrimaryContainer),
  1 => (c.secondaryContainer, c.onSecondaryContainer),
  2 => (c.tertiaryContainer, c.onTertiaryContainer),
  _ => (c.surfaceContainerHighest, c.onSurface),
};

class SetupPlayers extends StatelessWidget {
  const SetupPlayers({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();
    return SetupSection(
      title: 'Players',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < vm.players.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: context.spacing.sm),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _avatarColors(context.colors, i).$1,
                    foregroundColor: _avatarColors(context.colors, i).$2,
                    child: Text('${i + 1}'),
                  ),
                  SizedBox(width: context.spacing.sm),
                  Expanded(
                    child: TextFormField(
                      key: ValueKey('player-$i-of-${vm.players.length}'),
                      initialValue: vm.players[i],
                      decoration: InputDecoration(
                        labelText: 'Player ${i + 1}',
                        errorText: vm.isDuplicate(i)
                            ? 'Name already used'
                            : null,
                      ),
                      onChanged: (value) => vm.setPlayerName(i, value),
                    ),
                  ),
                  if (i >= GameSetupViewModel.minPlayers)
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Remove player',
                      onPressed: () => vm.removePlayer(i),
                    )
                  else
                    const SizedBox(width: kMinInteractiveDimension),
                ],
              ),
            ),
          if (vm.players.length < GameSetupViewModel.maxPlayers)
            TextButton.icon(
              onPressed: vm.addPlayer,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add player'),
            ),
          Text(
            'Names must be different',
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}