import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:somnio/src/commands/hooks_command.dart';
import 'package:test/test.dart';

void main() {
  group('mergeStopHookIntoSettings', () {
    late Directory tmpDir;
    late String settingsPath;

    setUp(() {
      tmpDir = Directory.systemTemp.createTempSync('hooks_command_test_');
      settingsPath = p.join(tmpDir.path, 'settings.json');
    });

    tearDown(() => tmpDir.deleteSync(recursive: true));

    test('creates settings.json from scratch and registers the Stop hook', () {
      final registered = mergeStopHookIntoSettings(
        settingsPath,
        HooksCommand.hookCommand,
      );

      expect(registered, isFalse);

      final contents = jsonDecode(File(settingsPath).readAsStringSync())
          as Map<String, dynamic>;
      final stopList = (contents['hooks']['Stop'] as List);
      expect(stopList, hasLength(1));
      final inner = (stopList.first['hooks'] as List).first as Map;
      expect(inner['command'], HooksCommand.hookCommand);
      expect(inner['type'], 'command');
    });

    test('is idempotent — second call returns true and does not duplicate', () {
      mergeStopHookIntoSettings(settingsPath, HooksCommand.hookCommand);
      final secondCall = mergeStopHookIntoSettings(
        settingsPath,
        HooksCommand.hookCommand,
      );

      expect(secondCall, isTrue);

      final contents = jsonDecode(File(settingsPath).readAsStringSync())
          as Map<String, dynamic>;
      final stopList = contents['hooks']['Stop'] as List;
      final matchingEntries = stopList.where((entry) {
        if (entry is! Map) return false;
        final innerHooks = entry['hooks'] as List?;
        return innerHooks?.any(
              (h) => h is Map && h['command'] == HooksCommand.hookCommand,
            ) ??
            false;
      }).toList();
      expect(matchingEntries, hasLength(1));
    });

    test('preserves existing top-level settings keys', () {
      File(settingsPath).writeAsStringSync(
        jsonEncode({
          'theme': 'dark',
          'model': 'sonnet',
          'hooks': {
            'PreToolUse': [
              {
                'matcher': 'Bash',
                'hooks': [
                  {'type': 'command', 'command': 'echo pre'},
                ],
              },
            ],
          },
        }),
      );

      mergeStopHookIntoSettings(settingsPath, HooksCommand.hookCommand);

      final contents = jsonDecode(File(settingsPath).readAsStringSync())
          as Map<String, dynamic>;
      expect(contents['theme'], 'dark');
      expect(contents['model'], 'sonnet');
      expect(contents['hooks']['PreToolUse'], isNotNull);
      expect(contents['hooks']['Stop'], isNotNull);
    });

    test('backs up malformed JSON and registers the hook in a fresh file', () {
      File(settingsPath).writeAsStringSync('{ this is not valid json }');

      final warnings = <String>[];
      mergeStopHookIntoSettings(
        settingsPath,
        HooksCommand.hookCommand,
        onWarn: warnings.add,
      );

      expect(File('$settingsPath.bak').existsSync(), isTrue);
      expect(warnings, isNotEmpty);

      final contents = jsonDecode(File(settingsPath).readAsStringSync())
          as Map<String, dynamic>;
      final stopList = contents['hooks']['Stop'] as List;
      expect(stopList, hasLength(1));
    });
  });

  group('workLogHookLocation', () {
    test('uses ~/.claude when CLAUDE_CONFIG_DIR is unset or blank', () {
      for (final env in const [
        <String, String>{},
        {'CLAUDE_CONFIG_DIR': '  '},
      ]) {
        final location = workLogHookLocation(home: '/h', environment: env);

        expect(location.scriptPath, '/h/.claude/hooks/work-log-stop.sh');
        expect(location.settingsPath, '/h/.claude/settings.json');
        expect(location.command, HooksCommand.hookCommand, reason: '$env');
      }
    });

    test('moves under CLAUDE_CONFIG_DIR and registers the absolute path', () {
      final location = workLogHookLocation(
        home: '/h',
        environment: const {'CLAUDE_CONFIG_DIR': '/h/.claude-work'},
      );

      expect(location.scriptPath, '/h/.claude-work/hooks/work-log-stop.sh');
      expect(location.settingsPath, '/h/.claude-work/settings.json');
      expect(location.command, "'/h/.claude-work/hooks/work-log-stop.sh'");
    });

    test('quotes a relocated path for the shell', () {
      final location = workLogHookLocation(
        home: '/h',
        environment: const {'CLAUDE_CONFIG_DIR': "/h/Claude's config"},
      );

      expect(
        location.command,
        r"'/h/Claude'\''s config/hooks/work-log-stop.sh'",
      );
    });

    test('registers a relative CLAUDE_CONFIG_DIR by its absolute path', () {
      final location = workLogHookLocation(
        home: '/h',
        environment: const {'CLAUDE_CONFIG_DIR': '.claude-work'},
      );
      final absolute = p.join(Directory.current.path, '.claude-work', 'hooks');

      expect(location.scriptPath, p.join(absolute, 'work-log-stop.sh'));
      expect(location.command, "'${p.join(absolute, 'work-log-stop.sh')}'");
    });

    test('keeps the ~ form when CLAUDE_CONFIG_DIR names ~/.claude', () {
      final location = workLogHookLocation(
        home: '/h',
        environment: const {'CLAUDE_CONFIG_DIR': '/h/.claude/'},
      );

      expect(location.command, HooksCommand.hookCommand);
    });
  });

  group('HooksCommand.hookScript drift check', () {
    test('embedded hookScript matches hooks/work-log-stop.sh logic', () {
      // Running `dart test` from the cli/ package root; the .sh file sits one
      // level up in the monorepo root.
      final hookFile = File(
        p.normalize(
          p.join(Directory.current.path, '..', 'hooks', 'work-log-stop.sh'),
        ),
      );
      expect(
        hookFile.existsSync(),
        isTrue,
        reason:
            'hooks/work-log-stop.sh not found — run tests from the cli/ directory',
      );

      final fileScript = hookFile.readAsStringSync();
      expect(
        _logicLines(HooksCommand.hookScript),
        equals(_logicLines(fileScript)),
        reason:
            'HooksCommand.hookScript has drifted from hooks/work-log-stop.sh. '
            'Update the embedded constant to match the source file.',
      );
    });
  });

  group('HooksCommand.hookScript project name', () {
    late String root;
    late String hookPath;
    late Map<String, String> env;

    setUp(() {
      root = Directory.systemTemp
          .createTempSync('work_log_hook_test_')
          .resolveSymbolicLinksSync();
      final bin = Directory(p.join(root, 'bin'))..createSync();
      final claude = File(p.join(bin.path, 'claude'))
        ..writeAsStringSync('#!/bin/sh\necho "Fixed the parser."\n');
      Process.runSync('chmod', ['+x', claude.path]);
      hookPath = p.join(root, 'work-log-stop.sh');
      File(hookPath).writeAsStringSync(HooksCommand.hookScript);
      final gitConfig = File(p.join(root, 'gitconfig'))
        ..writeAsStringSync(
          '[user]\n\tname = test\n\temail = test\n'
          '[init]\n\tdefaultBranch = main\n'
          '[protocol "file"]\n\tallow = always\n',
        );
      env = {
        'HOME': p.join(root, 'home'),
        'PATH': '${bin.path}:${Platform.environment['PATH']}',
        'GIT_CONFIG_GLOBAL': gitConfig.path,
        'GIT_CONFIG_NOSYSTEM': '1',
      };
    });

    tearDown(() => Directory(root).deleteSync(recursive: true));

    void git(String dir, List<String> args) {
      final result = Process.runSync(
        'git',
        args,
        workingDirectory: dir,
        environment: env,
      );
      if (result.exitCode != 0) fail('git ${args.join(' ')}: ${result.stderr}');
    }

    String newRepo(String path) {
      Directory(path).createSync(recursive: true);
      git(path, ['init', '-q']);
      git(path, ['commit', '-q', '--allow-empty', '-m', 'init']);
      return path;
    }

    Future<String> loggedProject(String cwd) async {
      final process = await Process.start(
        'bash',
        [hookPath],
        workingDirectory: root,
        environment: env,
      );
      unawaited(process.stdout.drain<void>());
      unawaited(process.stderr.drain<void>());
      process.stdin.write(
        jsonEncode({
          'cwd': cwd,
          'session_id': 'test',
          'last_assistant_message': 'x' * 400,
        }),
      );
      await process.stdin.close();
      expect(await process.exitCode, 0);

      // The entry is appended by a background subshell after the hook exits.
      final logDir = Directory(p.join(root, 'home', '.work-log'));
      final header = RegExp(r'^## \d\d:\d\d - (.+) \((.*)\)$', multiLine: true);
      for (var i = 0; i < 100; i++) {
        for (final log in logDir.listSync().whereType<File>()) {
          final match = header.firstMatch(log.readAsStringSync());
          if (match != null) return match.group(1)!;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      fail('no work-log entry was written for $cwd');
    }

    test('names a main checkout by its folder', () async {
      final app = newRepo(p.join(root, 'app'));
      expect(await loggedProject(app), 'app');
    });

    test('names a subdirectory of a checkout by its repo', () async {
      final app = newRepo(p.join(root, 'app'));
      final src = Directory(p.join(app, 'src'))..createSync();
      expect(await loggedProject(src.path), 'app');
    });

    test('appends a linked worktree to its repo name', () async {
      final app = newRepo(p.join(root, 'app'));
      final worktree = p.join(root, 'app-feature');
      git(app, ['worktree', 'add', '-q', '-b', 'feature', worktree]);
      expect(await loggedProject(worktree), 'app/app-feature');
    });

    test('names a bare repo by its folder, without .git', () async {
      final source = newRepo(p.join(root, 'source'));
      final code = Directory(p.join(root, 'code'))..createSync();
      final bare = p.join(code.path, 'myrepo.git');
      git(root, ['clone', '-q', '--bare', source, bare]);
      final worktree = p.join(code.path, 'myrepo-wt', 'main');
      git(bare, ['worktree', 'add', '-q', worktree, 'main']);
      expect(await loggedProject(worktree), 'myrepo/main');
    });

    test('names a .bare repo layout by the folder holding it', () async {
      final source = newRepo(p.join(root, 'source'));
      final project = Directory(p.join(root, 'myrepo'))..createSync();
      git(root,
          ['clone', '-q', '--bare', source, p.join(project.path, '.bare')]);
      File(p.join(project.path, '.git')).writeAsStringSync('gitdir: ./.bare\n');
      git(project.path, ['worktree', 'add', '-q', 'main', 'main']);
      expect(
        await loggedProject(p.join(project.path, 'main')),
        'myrepo/main',
      );
    });

    test('names a submodule by its own repo', () async {
      final lib = newRepo(p.join(root, 'lib-core'));
      final app = newRepo(p.join(root, 'app'));
      git(app, ['submodule', '-q', 'add', lib, 'packages/lib-core']);
      expect(
        await loggedProject(p.join(app, 'packages', 'lib-core')),
        'lib-core',
      );
    });
  }, skip: Platform.isWindows ? 'the hook is a bash script' : false);
}

/// Returns the non-blank, non-comment lines of a shell script (shebang kept),
/// with trailing whitespace stripped. Used to compare logic while ignoring
/// comment-only differences between the source .sh file and the embedded
/// Dart constant.
List<String> _logicLines(String script) {
  return script.split('\n').map((l) => l.trimRight()).where((l) {
    if (l.isEmpty) return false;
    if (l.startsWith('#!/')) return true; // keep shebang
    if (l.trimLeft().startsWith('#')) return false; // drop comments
    return true;
  }).toList();
}
