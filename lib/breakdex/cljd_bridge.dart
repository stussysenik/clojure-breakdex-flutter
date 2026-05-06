import 'package:flutter/widgets.dart';

import 'app.dart';

Widget buildBreakdexRoot() => const BreakdexBootstrap();

void runBreakdexApp() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(buildBreakdexRoot());
}
