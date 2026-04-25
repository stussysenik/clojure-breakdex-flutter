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

  static const _titles = ['Arsenal', 'Drill', 'Flow', 'Stats', 'Settings'];

  @override
  Widget build(BuildContext context) {
    final screens = [
      ArsenalScreen(onAdd: () => _openCreateMove(context)),
      const DrillScreen(),
      const FlowScreen(),
      const StatsScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          if (_index == 0)
            IconButton(
              tooltip: 'Add move',
              onPressed: () => _openCreateMove(context),
              icon: const Icon(Icons.add_circle_outline),
            ),
        ],
      ),
      body: SafeArea(child: screens[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.library_music_outlined),
            label: 'Arsenal',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            label: 'Drill',
          ),
          NavigationDestination(
            icon: Icon(Icons.alt_route_outlined),
            label: 'Flow',
          ),
          NavigationDestination(
            icon: Icon(Icons.query_stats_outlined),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            label: 'Settings',
          ),
        ],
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        12,
        BreakdexSpacing.screenEdge,
        0,
      ),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(BreakdexSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${state.moves.length} moves in rotation',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${due.length} due now • ${focusCategories(state).join(' • ')}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: store.setQueryValue,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search moves, categories, or notes',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Move'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: moves.isEmpty
                ? _EmptyState(
                    icon: Icons.music_off_outlined,
                    title: 'No moves match the current search.',
                    subtitle:
                        'Add a move or clear the query to rebuild the arsenal.',
                  )
                : ListView.separated(
                    itemCount: moves.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final move = moves[index];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(18),
                          leading: CircleAvatar(
                            backgroundColor: _levelColor(context, move.level),
                            child: Text(
                              move.name.characters.first.toUpperCase(),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                          title: Text(move.name),
                          subtitle: Text(
                            move.category.isEmpty
                                ? 'Uncategorized'
                                : move.category,
                          ),
                          trailing: _LevelPill(level: move.level),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => MoveDetailPage(moveId: move.id),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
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
      return const Padding(
        padding: EdgeInsets.all(BreakdexSpacing.screenEdge),
        child: _EmptyState(
          icon: Icons.celebration_outlined,
          title: 'All caught up.',
          subtitle:
              'No moves are due right now. Add a new move or lower a level to keep drilling.',
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(BreakdexSpacing.screenEdge),
      child: Column(
        children: [
          Row(
            children: [
              _SessionChip(label: 'Again', value: session.again),
              _SessionChip(label: 'Hard', value: session.hard),
              _SessionChip(label: 'Good', value: session.good),
              _SessionChip(label: 'Easy', value: session.easy),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(BreakdexSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    current.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current.category.isEmpty
                        ? 'Uncategorized'
                        : current.category,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(current.notes),
                  const SizedBox(height: 20),
                  Text('Focus score: ${current.focusScore}'),
                  const SizedBox(height: 4),
                  Text('Accuracy: ${session.accuracy}%'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: ReviewRating.values
                .map((rating) {
                  return FilledButton(
                    onPressed: () => store.rateMove(rating),
                    child: Text(ratingLabel(rating)),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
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
      padding: const EdgeInsets.all(BreakdexSpacing.screenEdge),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BreakdexSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggested flow',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                for (final suggestion in suggestions) ...[
                  Text(suggestion),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BreakdexSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Focus areas',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.isEmpty
                      ? [const Chip(label: Text('No due categories'))]
                      : categories
                            .map((category) => Chip(label: Text(category)))
                            .toList(growable: false),
                ),
              ],
            ),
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
      padding: const EdgeInsets.all(BreakdexSpacing.screenEdge),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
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
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BreakdexSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'By level',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                for (final level in MoveLevel.values) ...[
                  _LabeledValue(
                    label: levelLabel(level),
                    value: '${counts[level] ?? 0}',
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BreakdexSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Categories',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                for (final entry in categories.entries) ...[
                  _LabeledValue(label: entry.key, value: '${entry.value}'),
                  const SizedBox(height: 8),
                ],
              ],
            ),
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
      padding: const EdgeInsets.all(BreakdexSpacing.screenEdge),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BreakdexSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: BreakdexSpacing.sm),
                Text(
                  'Inherited from the source Breakdex design system, but kept in a smaller immutable runtime model.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: BreakdexSpacing.lg),
                _SettingsChoiceSection<ThemeSetting>(
                  title: 'Theme',
                  values: ThemeSetting.values,
                  selected: appearance.themeSetting,
                  labelFor: themeSettingLabel,
                  onSelected: store.setThemeSettingValue,
                ),
                const SizedBox(height: BreakdexSpacing.md),
                _SettingsChoiceSection<ViewingMode>(
                  title: 'Viewing',
                  values: ViewingMode.values,
                  selected: appearance.viewingMode,
                  labelFor: viewingModeLabel,
                  onSelected: store.setViewingModeValue,
                ),
                const SizedBox(height: BreakdexSpacing.md),
                _SettingsChoiceSection<AppFontFamily>(
                  title: 'Font',
                  values: AppFontFamily.values,
                  selected: appearance.fontFamily,
                  labelFor: fontFamilyLabel,
                  onSelected: store.setFontFamilyValue,
                ),
                const SizedBox(height: BreakdexSpacing.md),
                _AccentChoiceSection(
                  selected: appearance.accentPreset,
                  onSelected: store.setAccentPresetValue,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: BreakdexSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BreakdexSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Architecture',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: BreakdexSpacing.sm),
                const _LabeledValue(
                  label: 'State model',
                  value: 'Immutable submodels',
                ),
                const SizedBox(height: BreakdexSpacing.sm),
                const _LabeledValue(label: 'Updates', value: 'Pure reducers'),
                const SizedBox(height: BreakdexSpacing.sm),
                const _LabeledValue(
                  label: 'Theme system',
                  value: 'Token-driven ThemeData',
                ),
                const SizedBox(height: BreakdexSpacing.sm),
                const _LabeledValue(
                  label: 'Runtime',
                  value: 'Flutter + ValueNotifier',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: BreakdexSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(BreakdexSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Local data',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: BreakdexSpacing.sm),
                const Text(
                  'State is saved on device after every change so your rotation survives relaunches.',
                ),
                const SizedBox(height: BreakdexSpacing.md),
                FilledButton.tonal(
                  key: const Key('reset-local-data'),
                  onPressed: () => _confirmReset(context, store),
                  child: const Text('Reset Local Data'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsChoiceSection<T> extends StatelessWidget {
  const _SettingsChoiceSection({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelFor,
    required this.onSelected,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelFor;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: BreakdexSpacing.sm),
        Wrap(
          spacing: BreakdexSpacing.sm,
          runSpacing: BreakdexSpacing.sm,
          children: values
              .map(
                (value) => ChoiceChip(
                  selected: value == selected,
                  label: Text(labelFor(value)),
                  onSelected: (_) => onSelected(value),
                ),
              )
              .toList(growable: false),
        ),
      ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Accent', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: BreakdexSpacing.sm),
        Wrap(
          spacing: BreakdexSpacing.sm,
          runSpacing: BreakdexSpacing.sm,
          children: AccentPreset.values
              .map(
                (preset) => ChoiceChip(
                  selected: preset == selected,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: accentColorFor(preset),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: BreakdexSpacing.sm),
                      Text(accentPresetLabel(preset)),
                    ],
                  ),
                  onSelected: (_) => onSelected(preset),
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
        padding: const EdgeInsets.all(BreakdexSpacing.screenEdge),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(BreakdexSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LevelPill(level: move.level),
                  const SizedBox(height: 12),
                  Text(
                    move.category.isEmpty ? 'Uncategorized' : move.category,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(move.notes),
                  const SizedBox(height: 12),
                  Text('Focus score: ${move.focusScore}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(BreakdexSpacing.lg),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isEditing ? 'Edit Move' : 'New Move',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _category,
            decoration: const InputDecoration(labelText: 'Category'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
          const SizedBox(height: 16),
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
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(label),
              const SizedBox(height: 4),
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
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(BreakdexSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _levelColor(context, level),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          levelLabel(level),
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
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
        Expanded(child: Text(label)),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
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
      body: SafeArea(child: Center(child: Text('Loading Breakdex...'))),
    );
  }
}

Color _levelColor(BuildContext context, MoveLevel level) {
  final scheme = Theme.of(context).colorScheme;
  return switch (level) {
    MoveLevel.newMove => scheme.error,
    MoveLevel.learning => scheme.primary,
    MoveLevel.review => scheme.tertiary,
    MoveLevel.mastery => scheme.secondary,
  };
}
