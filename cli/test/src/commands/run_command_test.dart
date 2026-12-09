import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:somnio/src/content/content_loader.dart';
import 'package:somnio/src/content/skill_registry.dart';
import 'package:somnio/src/runner/plan_parser.dart';
import 'package:somnio/src/runner/rule_names.dart';
import 'package:somnio/src/utils/report_naming.dart';
import 'package:somnio/src/version.dart';
import 'package:test/test.dart';

/// `run_command.dart` carries `// coverage:ignore-file`, so the dispatch
/// logic that used to inline these comparisons has been extracted into
/// `rule_names.dart` — a pure, testable helper. These tests cover the exact
/// bugs that a hyphen/underscore mismatch previously caused:
///
/// - Bug A: the report-generator dispatch never fired because the check
///   compared against `_report_generator` while the parser produces the
///   hyphenated `report-generator`.
/// - Bug B: pre-flight artifacts (written as `${techPrefix}_tool_installer`)
///   were never found because the lookup used the bare, hyphenated rule
///   name (`tool-installer`) instead of the mapped artifact key.
void main() {
  group('report-generator dispatch', () {
    test('"report-generator" matches kReportGeneratorRuleName', () {
      const ruleName = 'report-generator';
      expect(ruleName == kReportGeneratorRuleName, isTrue);
    });

    test('legacy "_report_generator" style name does NOT match', () {
      const ruleName = 'flutter_report_generator';
      expect(ruleName == kReportGeneratorRuleName, isFalse);
      expect(ruleName.endsWith('_report_generator'), isTrue);
    });
  });

  group('report-format-enforcer chain', () {
    test('enforcer rule name constant resolves to report-format-enforcer', () {
      expect(kReportFormatEnforcerRuleName, 'report-format-enforcer');
    });
  });

  group('preflightKey', () {
    test('maps a flutter pre-flight rule name to its artifact key', () {
      expect(
        preflightKey('flutter', 'tool-installer'),
        'flutter_tool_installer',
      );
    });

    test('maps a nestjs pre-flight rule name to its artifact key', () {
      expect(
        preflightKey('nestjs', 'version-alignment'),
        'nestjs_version_alignment',
      );
    });

    test('rule names with no hyphens pass through unchanged', () {
      expect(
        preflightKey('flutter', 'testcoverage'),
        'flutter_testcoverage',
      );
    });
  });

  group('generator dispatch covers every runnable bundle', () {
    // Regression test for a bug that shipped twice: kReportGeneratorRuleName
    // only matched the health-audit bundles' `report-generator` step, so the
    // `*_plan` bundles' `best-practices-generator` terminal step silently
    // fell through to the regular `execute()` path and never wrote
    // `RunConfig.reportPath`. Asserting against the real PlanParser output
    // (not just the constants) is what would have caught it.
    test('every runnable bundle\'s terminal step dispatches to the generator',
        () {
      var repoRoot = p.dirname(Directory.current.path);
      if (!File(p.join(repoRoot, 'skills', 'flutter-health-audit', 'SKILL.md'))
          .existsSync()) {
        // Fallback: maybe tests run from repo root
        repoRoot = Directory.current.path;
      }
      final loader = ContentLoader(repoRoot);
      final parser = PlanParser();
      final runnable = SkillRegistry.skills.where(
        (b) =>
            b.id.endsWith('_health') ||
            b.id.endsWith('_plan') ||
            b.id.endsWith('_audit'),
      );
      for (final b in runnable) {
        final last = parser.parse(loader.loadPlan(b)).last.ruleName;
        expect(
          isReportGeneratorRule(last),
          isTrue,
          reason: '${b.id}: terminal step "$last" would skip '
              'executeReportGenerator and never write reportPath',
        );
        expect(formatEnforcerRuleFor(last), isNotNull, reason: b.id);
      }
    });
  });

  group('report file name covers every runnable bundle', () {
    // `_reportFileFromBundle` uses `SkillBundle.name` verbatim as the
    // report-type segment. That only holds while every runnable bundle's
    // `name` is kebab-case: a snake_case or capitalised `name` slipping into
    // the registry would silently produce a report file that breaks the
    // `YYYY-MM-DD-<project>-<type>.md` convention.
    final runnable = SkillRegistry.skills.where(
      (b) =>
          b.id.endsWith('_health') ||
          b.id.endsWith('_plan') ||
          b.id.endsWith('_audit'),
    );

    test('every runnable bundle name is a clean kebab-case report type', () {
      for (final b in runnable) {
        expect(
          b.name,
          matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')),
          reason: '${b.id}: name "${b.name}" is not kebab-case, so the '
              'report file name would not match the convention',
        );
        // The name must survive slugification untouched, otherwise the
        // report-type segment and the skill name would drift apart.
        expect(projectSlug(b.name), b.name, reason: b.id);
      }
    });

    test('every runnable bundle yields a conventional report file name', () {
      final date = DateTime(2026, 9, 14);
      for (final b in runnable) {
        final name = reportFileName(
          date: date,
          project: 'Hoopis_Backend',
          reportType: b.name,
        );
        expect(name, '2026-09-14-hoopis-backend-${b.name}.md', reason: b.id);
        expect(name, isNot(contains('_')), reason: b.id);
      }
    });

    test('health and plan bundles no longer collide on one name', () {
      // The old naming derived from `techPrefix`, so `flutter_health` and
      // `flutter_plan` both reduced to `flutter` and were told apart only by
      // an `_audit`/`_best_practices` suffix. Using `name` keeps them
      // distinct by construction.
      final names = runnable.map((b) => b.name).toList();
      expect(names.toSet().length, names.length);
    });
  });

  group('stale installed skills', () {
    // `run_command.dart` is coverage:ignore-file and reads the real HOME, so
    // this drives the CLI as a subprocess with a temporary HOME holding a
    // stale security-audit install and a stub `claude` binary on PATH.
    late Directory sandbox;
    late String home;
    late String project;
    late String fakeBin;

    setUp(() {
      sandbox = Directory.systemTemp.createTempSync('somnio_run_stale_');
      home = p.join(sandbox.path, 'home');
      project = p.join(sandbox.path, 'example-app');
      fakeBin = p.join(sandbox.path, 'bin');
      Directory(project).createSync(recursive: true);
      Directory(fakeBin).createSync(recursive: true);
      final claude = File(p.join(fakeBin, 'claude'))
        ..writeAsStringSync('#!/bin/sh\nexit 0\n');
      Process.runSync('chmod', ['+x', claude.path]);
    });

    tearDown(() => sandbox.deleteSync(recursive: true));

    void installTemplate(String generatedBy) {
      final bundle = SkillRegistry.findById('security_audit')!;
      final templateFile = bundle.templatePath!.split('/').last;
      File(
        p.join(home, '.claude', 'skills', bundle.name, 'assets', templateFile),
      )
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '## 12. Report Metadata\n\n| Field | Value |\n|---|---|\n'
          '| Generated by | $generatedBy |\n| Skill | security-audit |\n',
        );
    }

    Future<ProcessResult> runAudit() => Process.run(
          Platform.resolvedExecutable,
          [
            _cliScript(),
            'run',
            'security-audit',
            '--agent',
            'claude',
            '--model',
            'opus',
            '--project-name',
            'example-app',
          ],
          workingDirectory: project,
          environment: {
            'HOME': home,
            'PATH': '$fakeBin:${Platform.environment['PATH']}',
            // Blank, so a caller's Claude config dir never relocates the
            // install out of the fake home.
            'CLAUDE_CONFIG_DIR': '',
          },
        );

    test(
      'an older stamp aborts before pre-flight and any AI step',
      () async {
        installTemplate('Somnio CLI v0.0.1');
        final result = await runAudit();
        final output = '${result.stdout}${result.stderr}';
        expect(result.exitCode, isNot(0));
        expect(
          output,
          contains(
            'Installed security-audit skills are v0.0.1 but the CLI is '
            'v$packageVersion. Run `somnio skills update` and retry.',
          ),
        );
        expect(output, isNot(contains('Pre-flight')));
        expect(Directory(p.join(project, 'reports')).existsSync(), isFalse);
      },
      testOn: '!windows',
      timeout: const Timeout(Duration(minutes: 2)),
    );

    test(
      'a placeholder stamp aborts as an unknown install',
      () async {
        installTemplate('Somnio CLI vX.Y.Z');
        final result = await runAudit();
        final output = '${result.stdout}${result.stderr}';
        expect(result.exitCode, isNot(0));
        expect(output, contains('unknown install'));
        expect(output, contains('somnio skills update'));
        expect(output, isNot(contains('Pre-flight')));
      },
      testOn: '!windows',
      timeout: const Timeout(Duration(minutes: 2)),
    );

    Future<String> runSecurityAudit(List<String> extraArgs) async {
      File(p.join(project, 'package.json'))
          .writeAsStringSync('{"dependencies":{"next":"^16"}}');
      final result = await Process.run(
        Platform.resolvedExecutable,
        [
          _cliScript(),
          'run',
          'sa',
          ...extraArgs,
          '--agent',
          'claude',
          '--model',
          'opus',
          '--project-name',
          'example-app',
        ],
        workingDirectory: project,
        environment: {
          'HOME': home,
          'PATH': '$fakeBin:${Platform.environment['PATH']}',
          'CLAUDE_CONFIG_DIR': '',
        },
      );
      return '${result.stdout}${result.stderr}';
    }

    test(
      'a Next.js project runs nextjs-security-audit for sa and says how to '
      'install it',
      () async {
        final output = await runSecurityAudit([]);

        expect(
          output,
          contains('Next.js detected: running nextjs-security-audit instead '
              'of security-audit'),
        );
        expect(
          output,
          contains('somnio skills install --agent claude '
              '--skills nextjs_security_audit'),
        );
      },
      testOn: '!windows',
      timeout: const Timeout(Duration(minutes: 2)),
    );

    test(
      '--no-nextjs keeps security-audit in a Next.js project',
      () async {
        final output = await runSecurityAudit(['--no-nextjs']);

        expect(output, isNot(contains('Next.js detected')));
        expect(output, contains('Installed security-audit skills'));
      },
      testOn: '!windows',
      timeout: const Timeout(Duration(minutes: 2)),
    );
  });

  group('without a terminal', () {
    // The child process gets piped stdio, so `Prompts.isInteractive` is false
    // exactly as in CI. The stub `claude` writes the file each prompt asks
    // for, so the health audit succeeds and reaches the follow-up question.
    late Directory sandbox;
    late String home;
    late String project;
    late String fakeBin;

    setUp(() {
      sandbox = Directory.systemTemp.createTempSync('somnio_run_headless_');
      home = p.join(sandbox.path, 'home');
      project = p.join(sandbox.path, 'example-app');
      fakeBin = p.join(sandbox.path, 'bin');
      Directory(project).createSync(recursive: true);
      Directory(fakeBin).createSync(recursive: true);
      File(p.join(project, 'pubspec.yaml')).writeAsStringSync('name: x\n');
      const stub = '#!/bin/sh\n'
          'for a in "\$@"; do\n'
          '  printf \'%s\\n\' "\$a" | sed -n '
          '-e \'s/^Save your complete findings to: //p\' '
          '-e \'s/^Save the final report to: //p\' | while read -r f; do\n'
          '    mkdir -p "\$(dirname "\$f")"; echo ok > "\$f"\n'
          '  done\n'
          'done\n'
          'exit 0\n';
      // Two agents on PATH, so the agent menu is reached without --agent.
      for (final name in ['claude', 'codex']) {
        final bin = File(p.join(fakeBin, name))..writeAsStringSync(stub);
        Process.runSync('chmod', ['+x', bin.path]);
      }
      final bundle = SkillRegistry.findById('flutter_health')!;
      final skillDir = p.join(home, '.claude', 'skills', bundle.name);
      Directory(p.join(skillDir, 'assets')).createSync(recursive: true);
      Directory(p.join(skillDir, 'references')).createSync(recursive: true);
      File(p.join(skillDir, 'assets', bundle.templatePath!.split('/').last))
          .writeAsStringSync(
        '## 12. Report Metadata\n\n| Field | Value |\n|---|---|\n'
        '| Generated by | Somnio CLI v$packageVersion |\n',
      );
      final repoSkill = _repoSkillDir(bundle.name);
      for (final ref in Directory(p.join(repoSkill, 'references')).listSync()) {
        if (ref is File) {
          ref.copySync(p.join(skillDir, 'references', p.basename(ref.path)));
        }
      }
    });

    tearDown(() => sandbox.deleteSync(recursive: true));

    Future<ProcessResult> runHealth(List<String> args) => Process.run(
          Platform.resolvedExecutable,
          [
            _cliScript(),
            'run',
            'fh',
            ...args,
            '--project-name',
            'example-app',
            '--skip-validation',
            '--no-preflight',
          ],
          workingDirectory: project,
          environment: {
            'HOME': home,
            'PATH': '$fakeBin:/usr/bin:/bin',
            'CLAUDE_CONFIG_DIR': '',
          },
        );

    test(
      'a successful health audit answers the follow-up "no", exits 0 and '
      'prints the run hint',
      () async {
        final result = await runHealth(
          ['--agent', 'claude', '--model', 'opus'],
        );
        final output = '${result.stdout}${result.stderr}';

        expect(output, contains('Audit completed successfully'));
        expect(output, contains('somnio run fp && somnio run sa'));
        expect(output, isNot(contains('No terminal attached')));
        expect(result.exitCode, 0);
      },
      testOn: '!windows',
      timeout: const Timeout(Duration(minutes: 2)),
    );

    test(
      'with no --agent and no --model it picks the first agent and model '
      'instead of prompting',
      () async {
        final result = await runHealth([]);
        final output = '${result.stdout}${result.stderr}';

        expect(output, isNot(contains('No terminal attached')));
        expect(output, contains('Using Claude Code CLI'));
        expect(output, contains('Model: haiku'));
        expect(output, contains('Audit completed successfully'));
        expect(result.exitCode, 0);
      },
      testOn: '!windows',
      timeout: const Timeout(Duration(minutes: 2)),
    );
  });
}

String _cliScript() {
  final inCli = p.join(Directory.current.path, 'bin', 'somnio.dart');
  if (File(inCli).existsSync()) return inCli;
  return p.join(Directory.current.path, 'cli', 'bin', 'somnio.dart');
}

String _repoSkillDir(String name) {
  var repoRoot = p.dirname(Directory.current.path);
  if (!Directory(p.join(repoRoot, 'skills', name)).existsSync()) {
    repoRoot = Directory.current.path;
  }
  return p.join(repoRoot, 'skills', name);
}
