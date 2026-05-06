import 'dart:async';

import 'package:flutter/material.dart';

import 'automation.dart';
import '../cljd-out/breakdex/ui/shell.dart' as cljd_shell;
import 'domain.dart';
import 'persistence.dart';
import 'store.dart';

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
    try {
      final persistence = await BreakdexPersistence.open();
      final initialState = persistence.load() ?? seedState();
      if (!mounted) return;
      final store = BreakdexStore(
        initialState: initialState,
        persistState: persistence.save,
      );
      setState(() {
        _store = store;
      });

      unawaited(_applyAutomationFixture(persistence, store));
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'breakdex.app',
          context: ErrorDescription('while hydrating the Breakdex bootstrap'),
        ),
      );
      if (!mounted) return;
      final store = BreakdexStore(
        initialState: seedState(),
        persistState: (_) async {},
      );
      setState(() {
        _store = store;
      });
    }
  }

  Future<void> _applyAutomationFixture(
    BreakdexPersistence persistence,
    BreakdexStore store,
  ) async {
    final fixtureState = await BreakdexAutomationFixtureService()
        .initialStateIfRequested();
    if (!mounted || fixtureState == null || !identical(_store, store)) return;

    store.value = fixtureState;
    await persistence.save(fixtureState);
  }

  @override
  Widget build(BuildContext context) {
    return cljd_shell.build_breakdex_root(_store);
  }
}
