import 'dart:ui';

import 'package:flutter/material.dart';

import 'domain.dart';
import 'persistence.dart';
import 'store.dart';
import 'theme.dart';

class BreakdexBootstrap extends StatefulWidget {
  const BreakdexBootstrap({super.key});

  @override
  State<BreakdexBootstrap> createState() => _BreakdexBootstrapState();
}

class _BreakdexBootstrapState extends State<BreakdexBootstrap> {
  BreakdexStore? _store;

  @override
  void initState() {
    super.initState();
    _hydrate();
  }

  @override
  void dispose() {
    _store?.dispose();
    super.dispose();
  }

  Future<void> _hydrate() async {
    final persistence = await BreakdexPersistence.open();
    final initialState = persistence.load() ?? seedState();
    if (!mounted) return;
    setState(() {
      _store = BreakdexStore(
        initialState: initialState,
        persistState: persistence.save,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store == null) {
      const appearance = AppearancePreferences.defaults;
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Breakdex',
        themeMode: themeModeFor(appearance.themeSetting),
        theme: buildBreakdexTheme(
          brightness: Brightness.light,
          appearance: appearance,
        ),
        darkTheme: buildBreakdexTheme(
          brightness: Brightness.dark,
          appearance: appearance,
        ),
        home: const _LoadingScreen(),
      );
    }

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return BreakdexScope(
          store: store,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Breakdex',
            themeMode: themeModeFor(store.value.appearance.themeSetting),
            theme: buildBreakdexTheme(
              brightness: Brightness.light,
              appearance: store.value.appearance,
            ),
            darkTheme: buildBreakdexTheme(
              brightness: Brightness.dark,
              appearance: store.value.appearance,
            ),
            home: const BreakdexHome(),
          ),
        );
      },
    );
  }
}

class BreakdexHome extends StatefulWidget {
  const BreakdexHome({super.key});

  @override
  State<BreakdexHome> createState() => _BreakdexHomeState();
}

class _BreakdexHomeState extends State<BreakdexHome> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      ArsenalScreen(onAdd: () => _openCreateMove(context)),
      const DrillScreen(),
      const FlowScreen(),
      const StatsScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _index, children: screens),
      ),
      bottomNavigationBar: _BreakdexBottomNav(
        index: _index,
        onChanged: (value) => setState(() => _index = value),
      ),
    );
  }

  Future<void> _openCreateMove(BuildContext context) {
    return _openMoveEditor(context);
  }
}

Future<void> _openMoveEditor(BuildContext context, {MoveEntry? move}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => MoveEditorSheet(move: move),
  );
}

class ArsenalScreen extends StatelessWidget {
  const ArsenalScreen({required this.onAdd, super.key});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final store = BreakdexScope.of(context);
    final state = store.value;
    final moves = visibleMoves(state);
    final due = dueMoves(state);
    final focus = focusCategories(state);
    final focusSummary = focus.isEmpty ? 'Rotation in sync' : focus.join(' • ');
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.lg,
        BreakdexSpacing.screenEdge,
        kBottomNavigationBarHeight + BreakdexSpacing.xl,
      ),
      children: [
        _PageHeader(
          title: 'Arsenal',
          subtitle: 'Search, shape, and maintain the active move rotation.',
        ),
        const SizedBox(height: BreakdexSpacing.lg),
        _Panel(
          tone: BreakdexSurfaceTone.emphasis,
          raised: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${state.moves.length} moves in rotation',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: BreakdexSpacing.xs),
              Text(
                '${due.length} due now • $focusSummary',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: BreakdexSpacing.md),
              TextField(
                onChanged: store.setQueryValue,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search moves, categories, or notes',
                ),
              ),
              const SizedBox(height: BreakdexSpacing.md),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add Move'),
              ),
            ],
          ),
        ),
        const SizedBox(height: BreakdexSpacing.lg),
        if (moves.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: BreakdexSpacing.xxl),
            child: _EmptyState(
              icon: Icons.music_off_outlined,
              title: 'No moves match the current search.',
              subtitle: 'Add a move or clear the query to rebuild the arsenal.',
            ),
          )
        else
          ...moves.map(
            (move) => Padding(
              padding: const EdgeInsets.only(bottom: BreakdexSpacing.md),
              child: _MoveRowCard(move: move),
            ),
          ),
      ],
    );
  }
}

class DrillScreen extends StatelessWidget {
  const DrillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = BreakdexScope.of(context);
    final state = store.value;
    final current = currentReviewMove(state);
    final session = state.reviewSession;
    if (current == null) {
      return ListView(
        padding: EdgeInsets.fromLTRB(
          BreakdexSpacing.screenEdge,
          BreakdexSpacing.lg,
          BreakdexSpacing.screenEdge,
          kBottomNavigationBarHeight + BreakdexSpacing.xl,
        ),
        children: [
          _PageHeader(
            title: 'Drill',
            subtitle: 'Rate the next due move and keep the loop moving.',
          ),
          SizedBox(height: BreakdexSpacing.xxl),
          _EmptyState(
            icon: Icons.celebration_outlined,
            title: 'All caught up.',
            subtitle:
                'No moves are due right now. Add a new move or lower a level to keep drilling.',
          ),
        ],
      );
    }
    final semantic = BreakdexSemanticTheme.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.lg,
        BreakdexSpacing.screenEdge,
        kBottomNavigationBarHeight + BreakdexSpacing.xl,
      ),
      children: [
        const _PageHeader(
          title: 'Drill',
          subtitle: 'Rate the next due move and keep the loop moving.',
        ),
        const SizedBox(height: BreakdexSpacing.lg),
        Row(
          children: [
            _SessionChip(label: 'Again', value: session.again),
            _SessionChip(label: 'Hard', value: session.hard),
            _SessionChip(label: 'Good', value: session.good),
            _SessionChip(label: 'Easy', value: session.easy),
          ],
        ),
        const SizedBox(height: BreakdexSpacing.lg),
        _Panel(
          tone: BreakdexSurfaceTone.emphasis,
          raised: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LevelPill(level: current.level),
              const SizedBox(height: BreakdexSpacing.md),
              Text(
                current.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: BreakdexSpacing.xs),
              Text(
                current.category.isEmpty ? 'Uncategorized' : current.category,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: BreakdexSpacing.md),
              Text(current.notes),
              const SizedBox(height: BreakdexSpacing.lg),
              _LabeledValue(
                label: 'Focus score',
                value: '${current.focusScore}',
              ),
              const SizedBox(height: BreakdexSpacing.sm),
              _LabeledValue(label: 'Accuracy', value: '${session.accuracy}%'),
            ],
          ),
        ),
        const SizedBox(height: BreakdexSpacing.lg),
        Wrap(
          spacing: BreakdexSpacing.sm,
          runSpacing: BreakdexSpacing.sm,
          children: ReviewRating.values
              .map((rating) {
                return SizedBox(
                  width:
                      (MediaQuery.of(context).size.width -
                          (BreakdexSpacing.screenEdge * 2) -
                          BreakdexSpacing.sm) /
                      2,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: semantic.colorForRating(rating),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => store.rateMove(rating),
                    child: Text(ratingLabel(rating)),
                  ),
                );
              })
              .toList(growable: false),
        ),
      ],
    );
  }
}

class FlowScreen extends StatelessWidget {
  const FlowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = BreakdexScope.of(context).value;
    final suggestions = flowSuggestions(state);
    final categories = focusCategories(state);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.lg,
        BreakdexSpacing.screenEdge,
        kBottomNavigationBarHeight + BreakdexSpacing.xl,
      ),
      children: [
        const _PageHeader(
          title: 'Flow',
          subtitle: 'Translate the current rotation into short combo prompts.',
        ),
        const SizedBox(height: BreakdexSpacing.lg),
        _Panel(
          tone: BreakdexSurfaceTone.emphasis,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Suggested flow',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: BreakdexSpacing.md),
              for (final suggestion in suggestions) ...[
                _ActionTile(
                  icon: Icons.auto_awesome_outlined,
                  label: suggestion,
                  onTap: () {},
                  compact: true,
                ),
                const SizedBox(height: BreakdexSpacing.sm),
              ],
            ],
          ),
        ),
        const SizedBox(height: BreakdexSpacing.md),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Focus areas',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: BreakdexSpacing.md),
              Wrap(
                spacing: BreakdexSpacing.sm,
                runSpacing: BreakdexSpacing.sm,
                children: categories.isEmpty
                    ? [const _TagChip(label: 'No due categories')]
                    : categories
                          .map((category) => _TagChip(label: category))
                          .toList(growable: false),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = BreakdexScope.of(context).value;
    final counts = moveCountsByLevel(state);
    final categories = moveCountsByCategory(state);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.lg,
        BreakdexSpacing.screenEdge,
        kBottomNavigationBarHeight + BreakdexSpacing.xl,
      ),
      children: [
        const _PageHeader(
          title: 'Stats',
          subtitle: 'Track the mix, due load, and current review accuracy.',
        ),
        const SizedBox(height: BreakdexSpacing.lg),
        Wrap(
          spacing: BreakdexSpacing.md,
          runSpacing: BreakdexSpacing.md,
          children: [
            _StatCard(label: 'Total', value: state.moves.length.toString()),
            _StatCard(label: 'Due', value: dueMoves(state).length.toString()),
            _StatCard(
              label: 'Mastery',
              value: '${counts[MoveLevel.mastery] ?? 0}',
            ),
            _StatCard(
              label: 'Accuracy',
              value: '${state.reviewSession.accuracy}%',
            ),
          ],
        ),
        const SizedBox(height: BreakdexSpacing.md),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'By level',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: BreakdexSpacing.md),
              for (final level in MoveLevel.values) ...[
                _LabeledValue(
                  label: levelLabel(level),
                  value: '${counts[level] ?? 0}',
                ),
                const SizedBox(height: BreakdexSpacing.sm),
              ],
            ],
          ),
        ),
        const SizedBox(height: BreakdexSpacing.md),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Categories',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: BreakdexSpacing.md),
              for (final entry in categories.entries) ...[
                _LabeledValue(label: entry.key, value: '${entry.value}'),
                const SizedBox(height: BreakdexSpacing.sm),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = BreakdexScope.of(context);
    final state = store.value;
    final appearance = state.appearance;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.lg,
        BreakdexSpacing.screenEdge,
        kBottomNavigationBarHeight + BreakdexSpacing.xl,
      ),
      children: [
        const _PageHeader(
          title: 'Settings',
          subtitle: 'Standardized controls for theme, typography, and naming.',
        ),
        const SizedBox(height: BreakdexSpacing.xl),
        _SettingsSection(
          title: 'Appearance',
          subtitle:
              'Inherited from the source Breakdex design system, but kept in a smaller immutable runtime model.',
          child: Column(
            children: [
              _SettingsPanel(
                title: 'Viewing',
                child: _SegmentedPicker<ViewingMode>(
                  values: ViewingMode.values,
                  selected: appearance.viewingMode,
                  labelOf: viewingModeLabel,
                  onChanged: store.setViewingModeValue,
                ),
              ),
              const SizedBox(height: BreakdexSpacing.md),
              _SettingsPanel(
                title: 'Theme',
                child: _SegmentedPicker<ThemeSetting>(
                  values: ThemeSetting.values,
                  selected: appearance.themeSetting,
                  labelOf: themeSettingLabel,
                  onChanged: store.setThemeSettingValue,
                ),
              ),
              const SizedBox(height: BreakdexSpacing.md),
              _SettingsPanel(
                title: 'Font',
                child: Wrap(
                  spacing: BreakdexSpacing.sm,
                  runSpacing: BreakdexSpacing.sm,
                  children: AppFontFamily.values
                      .map((family) {
                        final isSelected = family == appearance.fontFamily;
                        return ChoiceChip(
                          label: Text(fontFamilyLabel(family)),
                          selected: isSelected,
                          onSelected: (_) => store.setFontFamilyValue(family),
                        );
                      })
                      .toList(growable: false),
                ),
              ),
              const SizedBox(height: BreakdexSpacing.md),
              _SettingsPanel(
                title: 'Accent',
                child: _AccentChoiceSection(
                  selected: appearance.accentPreset,
                  onSelected: store.setAccentPresetValue,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: BreakdexSpacing.xl),
        const _SettingsSection(
          title: 'Architecture',
          subtitle:
              'The runtime stays small, immutable, and predictable while matching the source app direction.',
          child: Column(
            children: [
              _SettingsPanel(
                title: 'Runtime',
                child: Column(
                  children: [
                    _LabeledValue(
                      label: 'State model',
                      value: 'Immutable submodels',
                    ),
                    SizedBox(height: BreakdexSpacing.sm),
                    _LabeledValue(label: 'Updates', value: 'Pure reducers'),
                    SizedBox(height: BreakdexSpacing.sm),
                    _LabeledValue(
                      label: 'Theme system',
                      value: 'Token-driven ThemeData',
                    ),
                    SizedBox(height: BreakdexSpacing.sm),
                    _LabeledValue(
                      label: 'Runtime',
                      value: 'Flutter + ValueNotifier',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: BreakdexSpacing.xl),
        _SettingsSection(
          title: 'Data',
          subtitle:
              'State is saved on device after every change so the rotation survives relaunches.',
          child: _SettingsPanel(
            title: 'Backup & Reset',
            child: _ActionTile(
              key: const Key('reset-local-data'),
              icon: Icons.delete_forever_outlined,
              label: 'Reset Local Data',
              onTap: () => _confirmReset(context, store),
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentedPicker<T> extends StatelessWidget {
  const _SegmentedPicker({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
      ),
      child: Row(
        children: values.map((value) {
          final isSelected = value == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(value),
              child: AnimatedContainer(
                duration: BreakdexMotion.fast,
                curve: BreakdexMotion.productive,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? colorScheme.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(BreakdexRadius.xs),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    labelOf(value),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? colorScheme.onSurface
                          : colorScheme.secondary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AccentChoiceSection extends StatelessWidget {
  const _AccentChoiceSection({
    required this.selected,
    required this.onSelected,
  });

  final AccentPreset selected;
  final ValueChanged<AccentPreset> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColorFor(selected),
                shape: BoxShape.circle,
                border: Border.all(color: accentColorFor(selected), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: accentColorFor(selected).withValues(alpha: 0.4),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(width: BreakdexSpacing.md),
            Text(
              accentPresetLabel(selected),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colorScheme.secondary),
            ),
          ],
        ),
        const SizedBox(height: BreakdexSpacing.md),
        Wrap(
          spacing: BreakdexSpacing.sm,
          runSpacing: BreakdexSpacing.sm,
          children: AccentPreset.values
              .map(
                (preset) => _AccentSwatch(
                  preset: preset,
                  selected: preset == selected,
                  onTap: () => onSelected(preset),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

Future<void> _confirmReset(BuildContext context, BreakdexStore store) async {
  final shouldReset = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Reset local data?'),
        content: const Text(
          'This restores the seeded Breakdex library and clears your current local progress.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      );
    },
  );
  if (shouldReset != true || !context.mounted) return;
  store.resetToSeed();
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Breakdex library reset on this device.')),
  );
}

class MoveDetailPage extends StatelessWidget {
  const MoveDetailPage({required this.moveId, super.key});

  final String moveId;

  @override
  Widget build(BuildContext context) {
    final store = BreakdexScope.of(context);
    final move = store.value.moves
        .where((entry) => entry.id == moveId)
        .firstOrNull;
    if (move == null) {
      return const Scaffold(
        body: SafeArea(child: Center(child: Text('Move not found'))),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(move.name),
        actions: [
          IconButton(
            tooltip: 'Edit move',
            onPressed: () => _openMoveEditor(context, move: move),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete move',
            onPressed: () => _confirmDeleteMove(context, store, move),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          BreakdexSpacing.screenEdge,
          BreakdexSpacing.lg,
          BreakdexSpacing.screenEdge,
          BreakdexSpacing.xl,
        ),
        children: [
          _Panel(
            tone: BreakdexSurfaceTone.emphasis,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LevelPill(level: move.level),
                const SizedBox(height: BreakdexSpacing.md),
                Text(
                  move.category.isEmpty ? 'Uncategorized' : move.category,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: BreakdexSpacing.md),
                Text(move.notes),
                const SizedBox(height: BreakdexSpacing.md),
                _LabeledValue(
                  label: 'Focus score',
                  value: '${move.focusScore}',
                ),
              ],
            ),
          ),
          const SizedBox(height: BreakdexSpacing.md),
          _Panel(
            child: Wrap(
              spacing: BreakdexSpacing.sm,
              runSpacing: BreakdexSpacing.sm,
              children: MoveLevel.values
                  .map((level) {
                    final selected = move.level == level;
                    return ChoiceChip(
                      selected: selected,
                      label: Text(levelLabel(level)),
                      onSelected: (_) => store.updateMove(move.id, level),
                    );
                  })
                  .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmDeleteMove(
  BuildContext context,
  BreakdexStore store,
  MoveEntry move,
) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Delete move?'),
        content: Text(
          'This removes ${move.name} from the local library on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );
  if (shouldDelete != true) return;
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  store.deleteMoveEntry(move.id);
  navigator.pop();
  messenger.showSnackBar(
    SnackBar(content: Text('${move.name} removed from this device.')),
  );
}

class MoveEditorSheet extends StatefulWidget {
  const MoveEditorSheet({this.move, super.key});

  final MoveEntry? move;

  @override
  State<MoveEditorSheet> createState() => _MoveEditorSheetState();
}

class _MoveEditorSheetState extends State<MoveEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _notes;

  bool get _isEditing => widget.move != null;

  @override
  void initState() {
    super.initState();
    final move = widget.move;
    _name = TextEditingController(text: move?.name ?? '');
    _category = TextEditingController(text: move?.category ?? '');
    _notes = TextEditingController(text: move?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = BreakdexScope.of(context);
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.md,
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.md + insets,
      ),
      child: _Panel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit Move' : 'New Move',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: BreakdexSpacing.md),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: BreakdexSpacing.sm),
            TextField(
              controller: _category,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: BreakdexSpacing.sm),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            const SizedBox(height: BreakdexSpacing.md),
            FilledButton(
              onPressed: () {
                final move = widget.move;
                if (move == null) {
                  store.addMoveEntry(
                    name: _name.text,
                    category: _category.text,
                    notes: _notes.text,
                  );
                } else {
                  store.editMoveEntry(
                    moveId: move.id,
                    name: _name.text,
                    category: _category.text,
                    notes: _notes.text,
                  );
                }
                Navigator.of(context).pop();
              },
              child: Text(_isEditing ? 'Save Changes' : 'Save Move'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionChip extends StatelessWidget {
  const _SessionChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: BreakdexSpacing.sm),
        child: _Panel(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: BreakdexSpacing.xs),
              Text('$value', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:
          (MediaQuery.of(context).size.width -
              (BreakdexSpacing.screenEdge * 2) -
              BreakdexSpacing.md) /
          2,
      child: _Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: BreakdexSpacing.sm),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.level});

  final MoveLevel level;

  @override
  Widget build(BuildContext context) {
    final semantic = BreakdexSemanticTheme.of(context);
    final color = semantic.colorForLevel(level);
    final isMono = semantic.isMonoOutline;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isMono ? Colors.transparent : color,
        border: Border.all(color: color, width: isMono ? 1.2 : 0),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          levelLabel(level),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: isMono ? color : Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _LabeledValue extends StatelessWidget {
  const _LabeledValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BreakdexSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BreakdexSurfaces.panel(
                context,
                tone: BreakdexSurfaceTone.muted,
                radius: BreakdexRadius.lg,
              ),
              child: Icon(icon, size: 28),
            ),
            const SizedBox(height: BreakdexSpacing.md),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: BreakdexSpacing.sm),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: _Panel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.hourglass_top_rounded, size: 32),
                SizedBox(height: BreakdexSpacing.md),
                Text('Loading Breakdex...'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _levelColor(BuildContext context, MoveLevel level) {
  return BreakdexSemanticTheme.of(context).colorForLevel(level);
}

class _BreakdexBottomNav extends StatelessWidget {
  const _BreakdexBottomNav({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: 0.85),
            border: Border(
              top: BorderSide(
                color: colorScheme.outline.withValues(alpha: 0.2),
                width: 0.5,
              ),
            ),
            boxShadow: BreakdexShadows.layered(brightness),
          ),
          child: BottomNavigationBar(
            currentIndex: index,
            onTap: onChanged,
            backgroundColor: Colors.transparent,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_rounded),
                label: 'Arsenal',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.style_outlined),
                label: 'Drill',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.auto_awesome_outlined),
                label: 'Flow',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.insights_rounded),
                label: 'Stats',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.tune_outlined),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: BreakdexSpacing.xs),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: BreakdexSpacing.xs),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: BreakdexSpacing.md),
        child,
      ],
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  const _SettingsPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.all(BreakdexSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: BreakdexSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(BreakdexSpacing.lg),
    this.tone = BreakdexSurfaceTone.base,
    this.raised = false,
    this.radius = BreakdexRadius.lg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BreakdexSurfaceTone tone;
  final bool raised;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BreakdexSurfaces.panel(
        context,
        tone: tone,
        raised: raised,
        radius: radius,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _MoveRowCard extends StatelessWidget {
  const _MoveRowCard({required this.move});

  final MoveEntry move;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(BreakdexRadius.lg),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => MoveDetailPage(moveId: move.id),
            ),
          );
        },
        child: _Panel(
          padding: const EdgeInsets.all(BreakdexSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _levelColor(context, move.level).withValues(
                    alpha: BreakdexSemanticTheme.of(context).isMonoOutline
                        ? 0.12
                        : 1,
                  ),
                  border: Border.all(color: _levelColor(context, move.level)),
                  borderRadius: BorderRadius.circular(BreakdexRadius.sm),
                ),
                alignment: Alignment.center,
                child: Text(
                  move.name.characters.first.toUpperCase(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: BreakdexSemanticTheme.of(context).isMonoOutline
                        ? _levelColor(context, move.level)
                        : theme.colorScheme.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: BreakdexSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(move.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: BreakdexSpacing.xs),
                    Text(
                      move.category.isEmpty ? 'Uncategorized' : move.category,
                      style: theme.textTheme.bodySmall,
                    ),
                    if (move.notes.isNotEmpty) ...[
                      const SizedBox(height: BreakdexSpacing.xs),
                      Text(
                        move.notes,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: BreakdexSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _LevelPill(level: move.level),
                  const SizedBox(height: BreakdexSpacing.sm),
                  Text(
                    'Focus ${move.focusScore}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BreakdexSurfaces.panel(
        context,
        tone: BreakdexSurfaceTone.muted,
        radius: 999,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BreakdexSpacing.md,
          vertical: BreakdexSpacing.sm,
        ),
        child: Text(label, style: Theme.of(context).textTheme.bodySmall),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
        child: _Panel(
          padding: EdgeInsets.symmetric(
            horizontal: BreakdexSpacing.md,
            vertical: compact ? BreakdexSpacing.sm : 14,
          ),
          radius: BreakdexRadius.sm,
          tone: BreakdexSurfaceTone.muted,
          child: Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: BreakdexSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final AccentPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = accentColorFor(preset);
    return Semantics(
      label: 'Accent ${accentPresetLabel(preset)}',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          key: Key('accent-${preset.name}'),
          duration: BreakdexMotion.fast,
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.white : color,
              width: selected ? 2.5 : 1.5,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
        ),
      ),
    );
  }
}
