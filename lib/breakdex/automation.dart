import 'package:flutter/foundation.dart';
import 'package:flutter_launch_arguments/flutter_launch_arguments.dart';

import 'domain.dart';

abstract class LaunchArgumentReader {
  Future<String?> getString(String key);
}

class FlutterLaunchArgumentReader implements LaunchArgumentReader {
  FlutterLaunchArgumentReader({FlutterLaunchArguments? launchArguments})
    : _launchArguments = launchArguments ?? FlutterLaunchArguments();

  final FlutterLaunchArguments _launchArguments;

  @override
  Future<String?> getString(String key) => _launchArguments.getString(key);
}

class BreakdexAutomationFixtureService {
  BreakdexAutomationFixtureService({LaunchArgumentReader? launchArguments})
    : _launchArguments = launchArguments ?? FlutterLaunchArgumentReader();

  static const fixtureKey = 'breakdexFixture';

  final LaunchArgumentReader _launchArguments;

  Future<AppState?> initialStateIfRequested() async {
    if (kReleaseMode) return null;

    try {
      final fixture = await _launchArguments.getString(fixtureKey);
      switch (fixture) {
        case 'review':
          return reviewFixtureState();
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }
}

AppState reviewFixtureState() {
  final now = DateTime.now();
  return AppState(
    query: '',
    appearance: AppearancePreferences.defaults,
    reviewSession: const ReviewSession(),
    combos: const [],
    moves: [
      MoveEntry(
        id: 'fixture-move-new',
        name: 'Fixture Swipe',
        category: 'Toprock',
        notes: 'Spot the landing and keep hips level through the jump.',
        level: MoveLevel.newMove,
        focusScore: 3,
        createdAt: now.subtract(const Duration(days: 3)),
        lastTrainedAt: now.subtract(const Duration(days: 2)),
        videoPath: 'assets/fixtures-green-beat.mp4',
        comboHints: const ['Fixture Windmill'],
      ),
      MoveEntry(
        id: 'fixture-move-learning',
        name: 'Fixture Windmill',
        category: 'Power',
        notes: 'Drive through the shoulders before opening the legs.',
        level: MoveLevel.learning,
        focusScore: 2,
        createdAt: now.subtract(const Duration(days: 2)),
        lastTrainedAt: now.subtract(const Duration(days: 1)),
        videoPath: 'assets/fixtures-red-beat.mp4',
        comboHints: const ['Fixture Freeze'],
      ),
      MoveEntry(
        id: 'fixture-move-mastery',
        name: 'Fixture Freeze',
        category: 'Freeze',
        notes: 'Stack the shelf cleanly before lifting both feet.',
        level: MoveLevel.mastery,
        focusScore: 0,
        createdAt: now.subtract(const Duration(days: 1)),
        lastTrainedAt: now.subtract(const Duration(hours: 12)),
        videoPath: 'assets/fixtures-blue-beat.mp4',
        comboHints: const ['Fixture Swipe'],
      ),
    ],
  );
}
