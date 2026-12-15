import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../viewmodels/game_setup_view_model.dart';
import 'setup_section.dart';

class SetupOpponent extends StatelessWidget {
  const SetupOpponent({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameSetupViewModel>();

    if (vm.isGuest) {
      return const SetupSection(
        title: 'Opponent',
        child: Card(
          child: ListTile(
            leading: Icon(Icons.lock_rounded),
            title: Text('Create an account to challenge friends'),
          ),
        ),
      );
    }

    final opponent = vm.opponent;
    return SetupSection(
      title: 'Opponent',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: vm.opponentQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: "Friend's nickname",
                    prefixIcon: const Icon(Icons.person_search_rounded),
                    errorText: vm.opponentError,
                  ),
                  onChanged: vm.setOpponentQuery,
                  onFieldSubmitted: (_) => vm.findOpponent(),
                ),
              ),
              SizedBox(width: context.spacing.sm),
              IntrinsicWidth(
                child: FilledButton(
                  onPressed: vm.opponentSearching ? null : vm.findOpponent,
                  child: Text(vm.opponentSearching ? 'Searching…' : 'Find'),
                ),
              ),
            ],
          ),
          if (opponent != null)
            Padding(
              padding: EdgeInsets.only(top: context.spacing.sm),
              child: Chip(
                avatar: Icon(
                  Icons.check_circle_rounded,
                  color: context.gameColors.correct,
                ),
                label: Text(opponent.nickname),
              ),
            ),
        ],
      ),
    );
  }
}