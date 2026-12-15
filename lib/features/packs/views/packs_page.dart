import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/responsive/responsive_layout.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/sync/connectivity_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/voice_command_button.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../game/models/game_config.dart';
import '../../game/repositories/question_repository.dart';
import '../models/question_pack.dart';
import '../repositories/pack_repository.dart';
import '../viewmodels/packs_view_model.dart';
import 'widgets/pack_card.dart';
import 'widgets/share_pack_sheet.dart';

/// Question Packs tab: my packs and packs shared with me.
class PacksPage extends StatelessWidget {
  const PacksPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Provided above the layout switch, so rotating keeps the state.
    return ChangeNotifierProvider(
      create: (context) => PacksViewModel(
        context.read<PackRepository>(),
        isGuest: context.read<AuthRepository>().currentPlayer?.isGuest ?? true,
        connectivity: context.read<ConnectivityService>(),
      )..load(),
      child: const _PacksView(),
    );
  }
}

class _PacksView extends StatefulWidget {
  const _PacksView();

  @override
  State<_PacksView> createState() => _PacksViewState();
}

class _PacksViewState extends State<_PacksView>
    with SingleTickerProviderStateMixin {
  // The controller is UI-only; the selected tab itself lives in the
  // view-model so it survives the widget being rebuilt.
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    final vm = context.read<PacksViewModel>();
    _tabs = TabController(length: 2, vsync: this, initialIndex: vm.selectedTab)
      ..addListener(() => vm.selectTab(_tabs.index));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PacksViewModel>();
    final onMyPacks = vm.selectedTab == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Question Packs'),
        actions: const [VoiceCommandButton()],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.folder_rounded), text: 'My packs'),
            Tab(icon: Icon(Icons.people_rounded), text: 'Shared with me'),
          ],
        ),
      ),
      body: vm.loading
          ? const Center(child: CircularProgressIndicator())
          : vm.error != null
          ? EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Something went wrong',
              message: vm.error!,
              actionLabel: 'Try again',
              onAction: vm.load,
            )
          : TabBarView(
              controller: _tabs,
              children: [
                vm.myPacks.isEmpty
                    ? EmptyState(
                        icon: Icons.style_rounded,
                        title: 'No packs yet',
                        message: 'Write your own questions and play them.',
                        actionLabel: 'Create your first pack',
                        onAction: () => _openEditor(context, vm),
                      )
                    : _PackCollection(packs: vm.myPacks),
                _SharedTab(vm: vm),
              ],
            ),
      floatingActionButton: onMyPacks
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(context, vm),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New pack'),
            )
          : FloatingActionButton.extended(
              onPressed: () => _showImportDialog(context, vm),
              icon: const Icon(Icons.download_rounded),
              label: const Text('Enter share code'),
            ),
    );
  }
}

/// Asks for a share code and adds the pack to "Shared with me".
Future<void> _showImportDialog(BuildContext context, PacksViewModel vm) async {
  // Kept outside the dialog's widgets so it can be read after it closes.
  String code = '';
  final added = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Add a shared pack'),
      content: TextField(
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(
          labelText: 'Share code',
          hintText: 'QA-7F3K',
          prefixIcon: Icon(Icons.qr_code_rounded),
        ),
        onChanged: (value) => code = value,
        onSubmitted: (_) => Navigator.of(dialogContext).pop(true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Add'),
        ),
      ],
    ),
  );
  if (added != true) return;
  final error = await vm.importByCode(code);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(error ?? 'Pack added')));
}

/// Confirms, deletes, then offers Undo in a SnackBar.
Future<void> _confirmDelete(
  BuildContext context,
  PacksViewModel vm,
  QuestionPack pack,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.delete_rounded),
      title: const Text('Delete pack?'),
      content: Text('"${pack.name}" and its questions will be removed.'),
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
  if (confirmed != true || !context.mounted) return;

  await vm.deletePack(pack);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('"${pack.name}" deleted'),
      action: SnackBarAction(label: 'Undo', onPressed: vm.undoDelete),
    ),
  );
}

/// Opens the editor; with [pack] it edits that pack, otherwise a new one.
/// The lists are read again afterwards, to show what was saved.
Future<void> _openEditor(
  BuildContext context,
  PacksViewModel vm, [
  QuestionPack? pack,
]) async {
  await context.push(AppRoutes.packEditor, extra: pack);
  await vm.load();
}

/// "Shared with me": pull down to fetch packs friends shared.
class _SharedTab extends StatelessWidget {
  const _SharedTab({required this.vm});

  final PacksViewModel vm;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final note = vm.sharedError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note != null)
          Container(
            color: context.colors.surfaceContainerHighest,
            padding: EdgeInsets.all(spacing.sm),
            child: Row(
              children: [
                const Icon(Icons.cloud_off_rounded),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Text(note, style: context.textStyles.bodySmall),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: vm.refreshShared,
            child: vm.sharedPacks.isEmpty
                // Scrollable, so pull-to-refresh works on the empty list too.
                ? ListView(
                    children: const [
                      EmptyState(
                        icon: Icons.people_outline_rounded,
                        title: 'Nothing shared yet',
                        message:
                            'Packs your friends share with you appear here. '
                            'Pull down to check again.',
                      ),
                    ],
                  )
                : _PackCollection(packs: vm.sharedPacks),
          ),
        ),
      ],
    );
  }
}

/// Phone: one column of cards. Wide: 2 columns (3 when very wide).
class _PackCollection extends StatelessWidget {
  const _PackCollection({required this.packs});

  final List<QuestionPack> packs;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    // Extra space at the bottom so the FAB doesn't cover the last card.
    final padding = EdgeInsets.fromLTRB(
      spacing.md,
      spacing.md,
      spacing.md,
      spacing.xl * 3,
    );

    return ResponsiveLayout(
      phone: ListView.separated(
        padding: padding,
        itemCount: packs.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
        itemBuilder: (context, i) => _buildCard(context, packs[i]),
      ),
      // A Wrap of equal-width cards instead of a GridView: each card takes
      // the height of its own content, so nothing overflows with long names
      // or large text settings.
      wide: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900 ? 3 : 2;
          final cardWidth =
              (constraints.maxWidth -
                  padding.horizontal -
                  spacing.sm * (columns - 1)) /
              columns;
          return SingleChildScrollView(
            padding: padding,
            child: Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: [
                for (final pack in packs)
                  SizedBox(width: cardWidth, child: _buildCard(context, pack)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(BuildContext context, QuestionPack pack) {
    final vm = context.read<PacksViewModel>();
    return PackCard(
      key: ValueKey(pack.id),
      pack: pack,
      // Straight to the game: a pack has its own questions and category.
      onPlay: pack.questionCount < QuestionRepository.minQuestions
          ? null
          : () => context.push(
              AppRoutes.question,
              extra: GameConfig(
                mode: GameMode.customPack,
                packId: pack.id,
                packName: pack.name,
                category: pack.category,
                questionCount: pack.questionCount,
              ),
            ),
      onShare: pack.isMine && !vm.isGuest
          ? () => showSharePackSheet(
              context,
              pack: pack,
              onShare: (nicknames) => vm.share(pack, nicknames),
            )
          : null,
      onEdit: pack.isMine ? () => _openEditor(context, vm, pack) : null,
      onDelete: pack.isMine ? () => _confirmDelete(context, vm, pack) : null,
    );
  }
}
