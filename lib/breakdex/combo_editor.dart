import 'package:flutter/material.dart';

import 'domain.dart';
import 'store.dart';
import 'theme.dart';
import 'ui.dart';

Future<void> showNewComboEditorSheet(
  BuildContext context,
  BreakdexStore store,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ComboEditorSheet(store: store),
  );
}

Future<void> showExistingComboEditorSheet(
  BuildContext context,
  BreakdexStore store,
  ComboEntry combo,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ComboEditorSheet(store: store, combo: combo),
  );
}

Future<void> confirmDeleteCombo(
  BuildContext context,
  BreakdexStore store,
  ComboEntry combo,
) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete combo?'),
      content: Text(
        'This removes ${combo.name} from the local combo list on this device.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (shouldDelete != true || !context.mounted) return;

  store.deleteComboEntry(combo.id);
  Navigator.of(context).pop();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${combo.name} removed from this device.')),
  );
}

class _ComboEditorSheet extends StatefulWidget {
  const _ComboEditorSheet({required this.store, this.combo});

  final BreakdexStore store;
  final ComboEntry? combo;

  @override
  State<_ComboEditorSheet> createState() => _ComboEditorSheetState();
}

class _ComboEditorSheetState extends State<_ComboEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _notesController;
  late final List<String> _moveIds;

  bool get _isEditing => widget.combo != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.combo?.name ?? '');
    _notesController = TextEditingController(text: widget.combo?.notes ?? '');
    _moveIds = List<String>.from(widget.combo?.moveIds ?? const <String>[]);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.store.value;
    final moves = List<MoveEntry>.from(state.moves);
    final selectedMoves = _moveIds
        .map((moveId) => moves.cast<MoveEntry?>().firstWhere(
              (move) => move?.id == moveId,
              orElse: () => null,
            ))
        .whereType<MoveEntry>()
        .toList();
    final insets = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.md,
        BreakdexSpacing.screenEdge,
        BreakdexSpacing.md + insets,
      ),
      child: SingleChildScrollView(
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit Combo' : 'New Combo',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: BreakdexSpacing.md),
              TextFormField(
                key: const Key('combo-name-field'),
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Name'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: BreakdexSpacing.sm),
              TextFormField(
                key: const Key('combo-notes-field'),
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: BreakdexSpacing.md),
              Text(
                'Sequence',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: BreakdexSpacing.sm),
              if (selectedMoves.isEmpty)
                Text(
                  'Add at least one move to save this combo.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                Column(
                  children: [
                    for (var index = 0; index < selectedMoves.length; index++)
                      _SelectedMoveRow(
                        key: Key('combo-selected-${selectedMoves[index].id}'),
                        index: index,
                        move: selectedMoves[index],
                        isFirst: index == 0,
                        isLast: index == selectedMoves.length - 1,
                        onMoveUp: () => _moveStep(index, index - 1),
                        onMoveDown: () => _moveStep(index, index + 1),
                        onRemove: () => _removeStep(index),
                      ),
                  ],
                ),
              const SizedBox(height: BreakdexSpacing.md),
              Text(
                'Available Moves',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: BreakdexSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final move in moves)
                      ListTile(
                        key: Key('combo-pick-${move.id}'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(move.name),
                        subtitle: move.category.isEmpty
                            ? null
                            : Text(move.category),
                        trailing: Icon(
                          _moveIds.contains(move.id)
                              ? Icons.check_circle
                              : Icons.add_circle_outline,
                        ),
                        onTap: _moveIds.contains(move.id)
                            ? null
                            : () => setState(() {
                                _moveIds.add(move.id);
                              }),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: BreakdexSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: BreakdexSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      key: const Key('save-combo-button'),
                      onPressed: _canSave
                          ? () {
                              widget.store.saveComboEntry(
                                comboId: widget.combo?.id,
                                name: _nameController.text,
                                notes: _notesController.text,
                                moveIds: _moveIds,
                              );
                              Navigator.of(context).pop();
                            }
                          : null,
                      child: Text(_isEditing ? 'Save Changes' : 'Save Combo'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _canSave => _nameController.text.trim().isNotEmpty && _moveIds.isNotEmpty;

  void _moveStep(int from, int to) {
    if (to < 0 || to >= _moveIds.length) return;
    setState(() {
      final moveId = _moveIds.removeAt(from);
      _moveIds.insert(to, moveId);
    });
  }

  void _removeStep(int index) {
    setState(() {
      _moveIds.removeAt(index);
    });
  }
}

class _SelectedMoveRow extends StatelessWidget {
  const _SelectedMoveRow({
    required this.index,
    required this.move,
    required this.isFirst,
    required this.isLast,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
    super.key,
  });

  final int index;
  final MoveEntry move;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: BreakdexSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: BreakdexSpacing.md,
        vertical: BreakdexSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
      ),
      child: Row(
        children: [
          Text('${index + 1}'),
          const SizedBox(width: BreakdexSpacing.md),
          Expanded(
            child: Text(
              move.name,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton(
            tooltip: 'Move up',
            onPressed: isFirst ? null : onMoveUp,
            icon: const Icon(Icons.arrow_upward_rounded, size: 18),
          ),
          IconButton(
            tooltip: 'Move down',
            onPressed: isLast ? null : onMoveDown,
            icon: const Icon(Icons.arrow_downward_rounded, size: 18),
          ),
          IconButton(
            tooltip: 'Remove move',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}
