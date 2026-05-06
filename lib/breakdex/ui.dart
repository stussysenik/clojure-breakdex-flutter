import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'domain.dart';
import 'theme.dart';

String formatColorHex(Color color) {
  return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

Color? tryParseColorHex(String input) {
  final normalized = input.trim().replaceAll('#', '');
  if (normalized.length != 6 && normalized.length != 8) return null;

  final buffer = StringBuffer();
  if (normalized.length == 6) buffer.write('FF');
  buffer.write(normalized.toUpperCase());

  final value = int.tryParse(buffer.toString(), radix: 16);
  return value == null ? null : Color(value);
}

Future<Color?> showColorEditorDialog(
  BuildContext context, {
  required Color initialColor,
  String title = 'Choose Color',
  String? subtitle,
  List<Color> presets = const [],
}) {
  return showDialog<Color>(
    context: context,
    builder: (_) => _ColorEditorDialog(
      initialColor: initialColor,
      title: title,
      subtitle: subtitle,
      presets: presets,
    ),
  );
}

class BreakdexBottomNav extends StatelessWidget {
  const BreakdexBottomNav({
    required this.index,
    required this.onChanged,
    super.key,
  });

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return _BreakdexBottomNav(index: index, onChanged: onChanged);
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LoadingScreen();
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    required this.title,
    required this.subtitle,
    this.action,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return _PageHeader(title: title, subtitle: subtitle, action: action);
  }
}

class Panel extends StatelessWidget {
  const Panel({
    required this.child,
    this.padding = const EdgeInsets.all(BreakdexSpacing.lg),
    this.tone = BreakdexSurfaceTone.base,
    this.raised = false,
    this.radius = BreakdexRadius.lg,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BreakdexSurfaceTone tone;
  final bool raised;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: padding,
      tone: tone,
      raised: raised,
      radius: radius,
      child: child,
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return _EmptyState(icon: icon, title: title, subtitle: subtitle);
  }
}

class MoveRowCard extends StatelessWidget {
  const MoveRowCard({required this.move, required this.onTap, super.key});

  final MoveEntry move;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _MoveRowCard(move: move, onTap: onTap);
  }
}

class SessionChip extends StatelessWidget {
  const SessionChip({required this.label, required this.value, super.key});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return _SessionChip(label: label, value: value);
  }
}

class LevelPill extends StatelessWidget {
  const LevelPill({required this.level, super.key});

  final MoveLevel level;

  @override
  Widget build(BuildContext context) {
    return _LevelPill(level: level);
  }
}

class LabeledValue extends StatelessWidget {
  const LabeledValue({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _LabeledValue(label: label, value: value);
  }
}

class StatCard extends StatelessWidget {
  const StatCard({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _StatCard(label: label, value: value);
  }
}

class TagChip extends StatelessWidget {
  const TagChip({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return _TagChip(label: label);
  }
}

class ActionTile extends StatelessWidget {
  const ActionTile({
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
    return _ActionTile(
      icon: icon,
      label: label,
      onTap: onTap,
      compact: compact,
    );
  }
}

class SettingsGearButton extends StatelessWidget {
  const SettingsGearButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _SettingsGearButton(onTap: onTap);
  }
}

class SettingsListGroup extends StatelessWidget {
  const SettingsListGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(BreakdexRadius.md),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.18)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(BreakdexRadius.md),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  color: colorScheme.outline.withValues(alpha: 0.12),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class SettingsListRow extends StatelessWidget {
  const SettingsListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.padding,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding:
              padding ??
              const EdgeInsets.symmetric(
                horizontal: BreakdexSpacing.md,
                vertical: 12,
              ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: BreakdexSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colorScheme.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: BreakdexSpacing.md),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ColorSettingTile extends StatelessWidget {
  const ColorSettingTile({
    required this.title,
    required this.color,
    required this.onTap,
    this.subtitle,
    this.leading,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(BreakdexRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BreakdexSpacing.md,
            vertical: 12,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: BreakdexSpacing.sm),
              ],
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: BreakdexSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colorScheme.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: BreakdexSpacing.sm),
              Icon(Icons.edit_outlined, size: 18, color: colorScheme.secondary),
            ],
          ),
        ),
      ),
    );
  }
}

class WipBadge extends StatelessWidget {
  const WipBadge({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _WipBadge(compact: compact);
  }
}

class _SessionChip extends StatelessWidget {
  const _SessionChip({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isZero = value == 0;
    return Expanded(
      child: AnimatedOpacity(
        duration: BreakdexMotion.moderate,
        opacity: isZero ? 0.45 : 1,
        child: Padding(
          padding: const EdgeInsets.only(right: BreakdexSpacing.sm),
          child: _Panel(
            padding: const EdgeInsets.symmetric(
              horizontal: BreakdexSpacing.sm,
              vertical: 12,
            ),
            radius: BreakdexRadius.sm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$value',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorEditorDialog extends StatefulWidget {
  const _ColorEditorDialog({
    required this.initialColor,
    required this.title,
    required this.presets,
    this.subtitle,
  });

  final Color initialColor;
  final String title;
  final String? subtitle;
  final List<Color> presets;

  @override
  State<_ColorEditorDialog> createState() => _ColorEditorDialogState();
}

class _ColorEditorDialogState extends State<_ColorEditorDialog> {
  late Color _color;
  late final TextEditingController _hexController;

  @override
  void initState() {
    super.initState();
    _color = widget.initialColor;
    _hexController = TextEditingController(text: formatColorHex(_color));
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _setColor(Color color) {
    setState(() {
      _color = color;
      _hexController.text = formatColorHex(color);
    });
  }

  void _applyHex(String value) {
    final parsed = tryParseColorHex(value);
    if (parsed != null) _setColor(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final previewText =
        ThemeData.estimateBrightnessForColor(_color) == Brightness.dark
        ? Colors.white
        : Colors.black;

    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.subtitle != null) ...[
              Text(
                widget.subtitle!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colorScheme.secondary),
              ),
              const SizedBox(height: BreakdexSpacing.md),
            ],
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: _color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _color.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Aa',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: previewText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: BreakdexSpacing.md),
            Center(
              child: Text(
                formatColorHex(_color),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            if (widget.presets.isNotEmpty) ...[
              const SizedBox(height: BreakdexSpacing.lg),
              Text(
                'Presets',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: colorScheme.secondary),
              ),
              const SizedBox(height: BreakdexSpacing.sm),
              Wrap(
                spacing: BreakdexSpacing.sm,
                runSpacing: BreakdexSpacing.sm,
                children: [
                  for (final preset in widget.presets)
                    GestureDetector(
                      onTap: () => _setColor(preset),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: preset,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _color.toARGB32() == preset.toARGB32()
                                ? colorScheme.onSurface
                                : colorScheme.outline.withValues(alpha: 0.2),
                            width: _color.toARGB32() == preset.toARGB32()
                                ? 2
                                : 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: BreakdexSpacing.lg),
            TextField(
              controller: _hexController,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[#0-9a-fA-F]')),
              ],
              decoration: const InputDecoration(
                hintText: '#AARRGGBB',
                helperText: 'RRGGBB or AARRGGBB',
                prefixIcon: Icon(Icons.tag_rounded),
              ),
              onSubmitted: _applyHex,
              onChanged: (value) {
                final hexLength = value.replaceAll('#', '').length;
                if (hexLength == 6 || hexLength == 8) {
                  _applyHex(value);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_color),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isZero = value == '0' || value == '0%';
    return SizedBox(
      width:
          (MediaQuery.of(context).size.width -
              (BreakdexSpacing.screenEdge * 2) -
              BreakdexSpacing.md) /
          2,
      child: AnimatedOpacity(
        duration: BreakdexMotion.moderate,
        opacity: isZero ? 0.4 : 1,
        child: _Panel(
          padding: const EdgeInsets.symmetric(
            horizontal: BreakdexSpacing.md,
            vertical: BreakdexSpacing.md,
          ),
          radius: BreakdexRadius.sm,
          raised: !isZero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: colorScheme.secondary),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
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
    final semantic = BreakdexSemanticTheme.of(context);
    final color = semantic.colorForLevel(level);
    final isMono = semantic.isMonoOutline;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isMono ? Colors.transparent : color.withValues(alpha: 0.14),
        border: isMono ? Border.all(color: color, width: 1.2) : null,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              levelLabel(level),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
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
            items: [
              BottomNavigationBarItem(
                icon: Semantics(
                  identifier: 'moves-tab',
                  child: Icon(Icons.grid_view_rounded),
                ),
                label: 'Moves',
              ),
              BottomNavigationBarItem(
                icon: Semantics(
                  identifier: 'drill-tab',
                  child: Icon(Icons.style_outlined),
                ),
                label: 'Drill',
              ),
              BottomNavigationBarItem(
                icon: Semantics(
                  identifier: 'progress-tab',
                  label: 'Progress, work in progress',
                  child: const _WipTabIcon(icon: Icons.insights_rounded),
                ),
                label: 'Progress',
              ),
              BottomNavigationBarItem(
                icon: Semantics(
                  identifier: 'lab-tab',
                  label: 'Lab, work in progress',
                  child: const _WipTabIcon(icon: Icons.science_outlined),
                ),
                label: 'Lab',
              ),
              BottomNavigationBarItem(
                icon: Semantics(
                  identifier: 'flow-tab',
                  label: 'Flow, work in progress',
                  child: const _WipTabIcon(icon: Icons.auto_awesome_outlined),
                ),
                label: 'Flow',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.subtitle, this.action});

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: colorScheme.onSurface),
              ),
              const SizedBox(height: BreakdexSpacing.xs),
              Text(
                subtitle,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(height: 1.35),
              ),
            ],
          ),
        ),
        if (action != null) ...[
          const SizedBox(width: BreakdexSpacing.md),
          action!,
        ],
      ],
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
  const _MoveRowCard({required this.move, required this.onTap});

  final MoveEntry move;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stateColor = _levelColor(context, move.level);
    return Semantics(
      identifier: 'move-row-${move.id}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(BreakdexRadius.sm),
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: BreakdexSpacing.sm),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(BreakdexRadius.sm),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Container(
                    width: 5,
                    decoration: BoxDecoration(
                      color: stateColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(BreakdexRadius.sm),
                        bottomLeft: Radius.circular(BreakdexRadius.sm),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: BreakdexSpacing.md,
                        vertical: 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            move.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: BreakdexSpacing.sm,
                            runSpacing: BreakdexSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (move.category.isNotEmpty)
                                _InlineLabel(label: move.category),
                              _LevelPill(level: move.level),
                            ],
                          ),
                          if (move.notes.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              move.notes,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BreakdexSpacing.md,
          vertical: 6,
        ),
        child: Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colorScheme.secondary),
        ),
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
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = colorScheme.onSurface;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(BreakdexRadius.sm),
        child: Container(
          constraints: BoxConstraints(minHeight: compact ? 48 : 56),
          padding: EdgeInsets.symmetric(
            horizontal: BreakdexSpacing.md,
            vertical: compact ? 12 : 14,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(BreakdexRadius.sm),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.32),
            ),
            boxShadow: BreakdexShadows.soft(Theme.of(context).brightness),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: compact ? 20 : 22),
              const SizedBox(width: BreakdexSpacing.md),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: color),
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

class _InlineLabel extends StatelessWidget {
  const _InlineLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: colorScheme.secondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: colorScheme.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGearButton extends StatelessWidget {
  const _SettingsGearButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      identifier: 'settings-gear',
      label: 'Settings',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.surface.withValues(alpha: 0.6),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: Icon(
            Icons.settings_outlined,
            size: 20,
            color: colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}

class _WipBadge extends StatelessWidget {
  const _WipBadge({required this.compact});

  final bool compact;

  static const _badgeColor = Color(0xFFD97706);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? BreakdexSpacing.sm : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: _badgeColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _badgeColor.withValues(alpha: 0.28)),
      ),
      child: Text(
        'WIP',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.brightness == Brightness.dark
              ? const Color(0xFFFFC57A)
              : _badgeColor,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _WipTabIcon extends StatelessWidget {
  const _WipTabIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        Positioned(
          right: -10,
          top: -6,
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: const BoxDecoration(
                color: Color(0xFFD97706),
                borderRadius: BorderRadius.all(Radius.circular(999)),
              ),
              child: Text(
                'WIP',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
