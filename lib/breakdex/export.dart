import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'domain.dart';
import 'store.dart';

const breakdexExportSchemaVersion = 1;

String encodeBreakdexExport(AppState state) {
  final payload = <String, Object?>{
    'schemaVersion': breakdexExportSchemaVersion,
    'exportedAt': DateTime.now().toIso8601String(),
    'appState': appStateToSnapshot(state),
  };
  return const JsonEncoder.withIndent('  ').convert(payload);
}

AppState? appStateFromBreakdexExport(String source) {
  try {
    final decoded = jsonDecode(source);
    if (decoded is Map && decoded['appState'] != null) {
      return appStateFromSnapshot(Map<String, Object?>.from(decoded['appState'] as Map));
    }
    return appStateFromSnapshot(decoded);
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}

Future<void> showExportDialog(
  BuildContext context,
  BreakdexStore store,
) async {
  final exportJson = encodeBreakdexExport(store.value);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Export Backup'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 420),
        child: SingleChildScrollView(
          child: SelectableText(
            exportJson,
            style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: exportJson));
            if (!dialogContext.mounted) return;
            Navigator.of(dialogContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Backup JSON copied to the clipboard.'),
              ),
            );
          },
          child: const Text('Copy JSON'),
        ),
      ],
    ),
  );
}
