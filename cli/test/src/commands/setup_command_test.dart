import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:somnio/src/installers/skill_manifest.dart';
import 'package:test/test.dart';

void main() {
  late Directory home;

  setUp(() {
    home = Directory.systemTemp.createTempSync('setup_command_test_');
  });

  tearDown(() {
    if (home.existsSync()) home.deleteSync(recursive: true);
  });

  // macOS detects Cursor by its app bundle, which no temp HOME can hide.
  final cursorAppInstalled = Directory('/Applications/Cursor.app').existsSync();

  test("keeps a hand-written Kimi Code folder with a skill's name", () async {
    const name = 'git-commit-format';
    final skills = p.join(home.path, '.kimi-code', 'skills');
    final own = File(p.join(skills, name, 'SKILL.md'))
      ..createSync(recursive: true)
      ..writeAsStringSync('mine');
    final example = File(p.join(skills, name, 'examples', 'e.md'))
      ..createSync(recursive: true)
      ..writeAsStringSync('mine');

    // No agent binary is found, so only the folder above selects Kimi Code.
    final result = await runSetup(home);

    expect('${result.stdout}${result.stderr}', contains('kept'));
    expect(own.readAsStringSync(), 'mine');
    expect(example.existsSync(), isTrue);
    final manifest = SkillManifest.load(skills);
    expect(manifest.entryFor(name), isNull);
    expect(manifest.skillNames, isNotEmpty);
  });

  test(
    "fails when Kimi Code's folder is really protected Claude Code skills",
    () async {
      final claudeSkills = Directory(p.join(home.path, '.claude', 'skills'));
      final userSkill = File(p.join(claudeSkills.path, 'mine', 'SKILL.md'))
        ..createSync(recursive: true)
        ..writeAsStringSync('mine');
      Directory(p.join(home.path, '.kimi-code')).createSync();
      Link(p.join(home.path, '.kimi-code', 'skills'))
          .createSync(claudeSkills.path);

      // Claude Code is relocated to a profile folder that does not exist, so
      // it is not detected and `~/.claude/skills` is protected.
      final result = await runSetup(
        home,
        extraEnvironment: {
          'CLAUDE_CONFIG_DIR': p.join(home.path, 'claude-alt'),
        },
      );
      final output = '${result.stdout}${result.stderr}';

      expect(result.exitCode, 70, reason: output);
      expect(output, contains('Claude Code (not found)'));
      expect(
        output,
        contains(
          "Kimi Code: ${p.join(home.path, '.kimi-code', 'skills')} is really "
          "a protected folder (another profile's config)",
        ),
      );
      expect(
        claudeSkills.listSync().map((entity) => p.basename(entity.path)),
        ['mine'],
      );
      expect(userSkill.readAsStringSync(), 'mine');
    },
  );

  test(
    'fails when no agent is detected',
    () async {
      final result = await runSetup(home);
      final output = '${result.stdout}${result.stderr}';

      expect(result.exitCode, 70, reason: output);
      expect(output, contains('No AI agents detected.'));
    },
    skip: cursorAppInstalled
        ? '/Applications/Cursor.app makes Cursor a detected agent'
        : false,
  );
}

/// Runs `somnio setup --skip-cli` with [home] as the only home and no agent
/// binary on PATH, so only folders under [home] select agents.
Future<ProcessResult> runSetup(
  Directory home, {
  Map<String, String> extraEnvironment = const {},
}) =>
    Process.run(
      Platform.resolvedExecutable,
      [p.absolute('bin', 'somnio.dart'), 'setup', '--skip-cli'],
      workingDirectory: home.path,
      includeParentEnvironment: false,
      environment: {
        'HOME': home.path,
        'USERPROFILE': home.path,
        'PATH': '',
        ...extraEnvironment,
      },
    );
