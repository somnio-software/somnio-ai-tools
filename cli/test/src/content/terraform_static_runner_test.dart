// The Terraform health audit runs terraform, tofu and tflint only through the
// POSIX sh script that skills/terraform-health-audit/references/static-runner.md
// ships between two marker lines. These tests extract that script with the
// command the doc gives and run it against stub binaries in a throwaway
// repository, so they prove the contract the audit promises: no cloud
// credential reaches a tool, the audited repository is never the working
// directory or written, and only version, fmt -check, init -backend=false,
// validate and the tflint calls exist.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const _begin = '<!-- tf-static.sh:begin -->';
const _end = '<!-- tf-static.sh:end -->';
const _scriptPath = 'reports/.artifacts/terraform-health-audit/tf-static.sh';

/// Credentials and tokens a developer's shell commonly carries; the runner
/// must not forward any of them.
const _secrets = <String, String>{
  'AWS_ACCESS_KEY_ID': 'leak-aws-id',
  'AWS_SECRET_ACCESS_KEY': 'leak-aws-secret',
  'AWS_PROFILE': 'leak-profile',
  'GOOGLE_APPLICATION_CREDENTIALS': '/leak/gcp.json',
  'ARM_CLIENT_SECRET': 'leak-arm',
  'AZURE_CLIENT_SECRET': 'leak-azure',
  'TF_TOKEN_app_terraform_io': 'leak-tfc',
  'TF_VAR_password': 'leak-password',
  'GITHUB_TOKEN': 'leak-github',
  'SSH_AUTH_SOCK': '/leak/agent.sock',
  'KUBECONFIG': '/leak/kubeconfig',
};

// Logs one line per call, then answers like the real tool would for the few
// invocations the runner may make.
const _stub = r'''#!/bin/sh
leaks=$(find . \( -name .git -o -name .terraform -o -name '*.tfstate*' \) | grep -c .)
printf 'argv=%s|pwd=%s|home=%s|aws_md=%s|gce_md=%s|leaks=%s|env=%s\n' \
  "$*" "$(pwd -P)" "$HOME" "${AWS_EC2_METADATA_DISABLED-}" \
  "${GCE_METADATA_HOST-}" "$leaks" \
  "$(env | cut -d= -f1 | sort | tr '\n' ,)" >> '@LOG@'
case $1 in
  version) echo 'Terraform v1.9.0' ;;
  validate) echo '{"valid":true,"error_count":0,"warning_count":0,"diagnostics":[]}' ;;
esac
exit 0
''';

String _repoRoot() {
  var dir = Directory.current;
  while (true) {
    if (Directory(p.join(dir.path, 'skills')).existsSync()) return dir.path;
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Could not locate repo root from ${Directory.current}');
    }
    dir = parent;
  }
}

/// One line of the stub's call log.
final class _Call {
  _Call(String line)
      : _fields = {
          for (final field in line.split('|'))
            field.substring(0, field.indexOf('=')):
                field.substring(field.indexOf('=') + 1),
        };

  final Map<String, String> _fields;

  List<String> get args => _fields['argv']!.split(' ');
  String get pwd => _fields['pwd']!;
  String get home => _fields['home']!;
  String get awsMetadata => _fields['aws_md']!;
  String get gceMetadata => _fields['gce_md']!;
  String get leaks => _fields['leaks']!;
  Set<String> get envNames =>
      _fields['env']!.split(',').where((n) => n.isNotEmpty).toSet();
}

/// A throwaway layout: the audited repository, stub binaries, a fake home,
/// the TMPDIR the runner gets and the stub's call log, all siblings.
final class _Sandbox {
  _Sandbox._(this.root);

  factory _Sandbox.create() {
    final root = Directory.systemTemp
        .createTempSync('tf_static_test_')
        .resolveSymbolicLinksSync();
    final sandbox = _Sandbox._(root);
    for (final dir in [
      sandbox.fixture,
      sandbox.bin,
      sandbox.home,
      sandbox.tmp,
    ]) {
      Directory(dir).createSync(recursive: true);
    }
    File(sandbox.log).writeAsStringSync('');
    sandbox
      ..write(
          'main.tf',
          'provider "aws" {}\nmodule "m" {\n'
              '  source = "./modules/m"\n}\n')
      ..write('modules/m/main.tf', 'resource "null_resource" "x" {}\n')
      ..write('envs/dev/main.tf', 'terraform {\n  backend "s3" {}\n}\n')
      ..write('terraform.tfstate', '{"serial":1}\n')
      ..write('envs/dev/terraform.tfstate.backup', '{"serial":0}\n')
      ..write('.terraform/providers/x', 'cached\n')
      ..write('.git/HEAD', 'ref: refs/heads/main\n');
    sandbox.installStub(sandbox.bin, 'terraform');
    sandbox.installStub(sandbox.bin, 'tflint');
    return sandbox;
  }

  final String root;

  String get fixture => p.join(root, 'fixture');
  String get bin => p.join(root, 'bin');
  String get home => p.join(root, 'home');
  String get tmp => p.join(root, 'tmp');
  String get log => p.join(root, 'calls.log');

  void write(String relative, String text) => File(p.join(fixture, relative))
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

  String installStub(String dir, String name) {
    final stub = File(p.join(dir, name))
      ..createSync(recursive: true)
      ..writeAsStringSync(_stub.replaceAll('@LOG@', log));
    Process.runSync('chmod', ['+x', stub.path]);
    return stub.path;
  }

  List<_Call> calls() => File(log)
      .readAsLinesSync()
      .where((line) => line.isNotEmpty)
      .map(_Call.new)
      .toList();

  /// Runs the doc's extraction command from the repository root.
  ProcessResult extract(String command) => Process.runSync(
        '/bin/sh',
        ['-c', command],
        workingDirectory: fixture,
        environment: {'PATH': '/usr/bin:/bin', 'HOME': home},
        includeParentEnvironment: false,
      );

  ProcessResult run(
    List<String> args, {
    List<String>? pathDirs,
    Map<String, String> env = const {},
  }) =>
      Process.runSync(
        '/bin/sh',
        [_scriptPath, ...args],
        workingDirectory: fixture,
        environment: {
          ..._secrets,
          'PATH': (pathDirs ?? [bin, '/usr/bin', '/bin']).join(':'),
          'HOME': home,
          'TMPDIR': tmp,
          ...env,
        },
        includeParentEnvironment: false,
      );

  /// Every entry of the repository outside `reports`, with file contents.
  Map<String, String> fixtureSnapshot() => {
        for (final entity
            in Directory(fixture).listSync(recursive: true, followLinks: false))
          if (!p.isWithin(p.join(fixture, 'reports'), entity.path) &&
              entity.path != p.join(fixture, 'reports'))
            p.relative(entity.path, from: fixture): switch (entity) {
              File() => entity.readAsStringSync(),
              Directory() => '<dir>',
              _ => '<other>',
            },
      };

  List<String> leftoverRunnerDirs(String parent) => Directory(parent)
      .listSync()
      .map((e) => p.basename(e.path))
      .where((name) => name.startsWith('tf-static.'))
      .toList();

  void dispose() => Directory(root).deleteSync(recursive: true);
}

void main() {
  final skipReason = switch (Platform.isWindows) {
    true => 'the runner is a POSIX sh script; there is no sh on Windows',
    false when !File('/bin/sh').existsSync() => 'no /bin/sh on this host',
    false => null,
  };
  final doc = File(
    p.join(
      _repoRoot(),
      'skills',
      'terraform-health-audit',
      'references',
      'static-runner.md',
    ),
  );
  final text = doc.readAsStringSync();
  final extraction = RegExp(
    r'^## Extraction$[\s\S]*?^```sh\n([\s\S]*?)^```$',
    multiLine: true,
  ).firstMatch(text)?.group(1);
  final extractionCommand = extraction?.replaceAll(
    '<path of static-runner.md>',
    doc.path,
  );

  late _Sandbox sandbox;

  setUp(() => sandbox = _Sandbox.create());
  tearDown(() => sandbox.dispose());

  /// Extracts the script as the doc says, then runs a subcommand.
  ProcessResult runScript(
    List<String> args, {
    List<String>? pathDirs,
    Map<String, String> env = const {},
  }) {
    final extracted = sandbox.extract(extractionCommand!);
    expect(extracted.exitCode, 0, reason: '${extracted.stderr}');
    return sandbox.run(args, pathDirs: pathDirs, env: env);
  }

  group('static-runner.md extraction', () {
    test(
        'marks exactly one begin and one end line and has an Extraction '
        'command', () {
      expect(_begin.allMatches(text), hasLength(1));
      expect(_end.allMatches(text), hasLength(1));
      expect(extractionCommand, isNotNull,
          reason: 'no sh fence under "## Extraction"');
    });

    test('yields a non-empty script that sh -n accepts and holds no fence', () {
      final result = sandbox.extract(extractionCommand!);
      final script = File(p.join(sandbox.fixture, _scriptPath));

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(script.readAsStringSync(), startsWith('#!/bin/sh\n'));
      expect(script.readAsStringSync(), isNot(contains('```')));
      expect(
        Process.runSync('/bin/sh', ['-n', script.path]).exitCode,
        0,
      );
    }, skip: skipReason);

    for (final (link, parents, linksToFile) in [
      ('reports', <String>[], false),
      ('reports/.artifacts', ['reports'], false),
      (
        'reports/.artifacts/terraform-health-audit',
        ['reports/.artifacts'],
        false,
      ),
      (_scriptPath, ['reports/.artifacts/terraform-health-audit'], true),
    ]) {
      test('refuses a symlinked $link and writes nothing through it', () {
        final elsewhere = Directory(p.join(sandbox.root, 'elsewhere'))
          ..createSync();
        final victim = File(p.join(elsewhere.path, 'victim'))
          ..writeAsStringSync('keep');
        for (final parent in parents) {
          Directory(p.join(sandbox.fixture, parent))
              .createSync(recursive: true);
        }
        Link(p.join(sandbox.fixture, link)).createSync(
          switch (linksToFile) {
            true => victim.path,
            false => elsewhere.path,
          },
        );

        final result = sandbox.extract(extractionCommand!);

        expect(result.exitCode, isNot(0));
        expect(result.stderr, contains('$link is a symlink'));
        expect(
          elsewhere.listSync().map((e) => p.basename(e.path)),
          ['victim'],
        );
        expect(victim.readAsStringSync(), 'keep');
      }, skip: skipReason);
    }
  });

  group('tf-static.sh', () {
    group('credential scrubbing', () {
      test('validate hands the tools none of the caller\'s credentials', () {
        final result = runScript(['validate']);

        final seen = sandbox.calls().expand((c) => c.envNames).toSet();
        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect(seen, isNotEmpty);
        expect(seen.intersection(_secrets.keys.toSet()), isEmpty);
      }, skip: skipReason);

      test(
          'validate points HOME into the temporary directory, not the '
          'caller\'s home', () {
        runScript(['validate']);

        final homes = sandbox.calls().map((c) => c.home).toList();
        expect(homes, isNotEmpty);
        expect(
            homes, everyElement(startsWith(p.join(sandbox.tmp, 'tf-static.'))));
        expect(homes, everyElement(isNot(sandbox.home)));
      }, skip: skipReason);

      test(
          'validate sets the no-prompt, no-config and closed-metadata '
          'switches', () {
        runScript(['validate']);

        final calls = sandbox.calls();
        expect(calls, isNotEmpty);
        for (final call in calls) {
          expect(
            call.envNames,
            containsAll([
              'GIT_CONFIG_NOSYSTEM',
              'GIT_CONFIG_GLOBAL',
              'GIT_TERMINAL_PROMPT',
              'GIT_SSH_COMMAND',
              'AWS_EC2_METADATA_DISABLED',
              'GCE_METADATA_HOST',
              'TF_CLI_CONFIG_FILE',
              'TF_PLUGIN_CACHE_DIR',
              'TF_IN_AUTOMATION',
            ]),
          );
        }
        expect(calls.map((c) => c.awsMetadata), everyElement('true'));
        expect(calls.map((c) => c.gceMetadata), everyElement('127.0.0.1:1'));
      }, skip: skipReason);

      test('refuses a TMPDIR inside the repository and leaves nothing there',
          () {
        final inside = Directory(p.join(sandbox.fixture, 'scratch'))
          ..createSync();

        final result = runScript(['validate'], env: {'TMPDIR': inside.path});

        expect(result.exitCode, 2);
        expect(result.stderr, contains('TMPDIR is inside the repository'));
        expect(sandbox.leftoverRunnerDirs(inside.path), isEmpty);
        expect(File(sandbox.log).readAsStringSync(), isEmpty);
      }, skip: skipReason);
    });

    group('which invocations exist', () {
      test(
          'validate runs init with -backend=false and -input=false, then '
          'reports each root ok', () {
        final result = runScript(['validate']);

        final inits =
            sandbox.calls().map((c) => c.args).where((a) => a.first == 'init');
        expect(inits, hasLength(2));
        expect(
          inits,
          everyElement(containsAll(['-backend=false', '-input=false'])),
        );
        expect(
          (result.stdout as String).split('\n'),
          containsAllInOrder([
            'engine=terraform',
            '== root: envs/dev status: ok reason: none',
            '== root: . status: ok reason: none',
            'providers_downloaded=none',
          ]),
        );
      }, skip: skipReason);

      test('fmt only ever checks and never rewrites', () {
        final result = runScript(['fmt']);

        final fmts = sandbox
            .calls()
            .map((c) => c.args)
            .where((a) => a.first == 'fmt')
            .toList();
        expect(fmts, hasLength(1));
        expect(fmts.single, contains('-check'));
        expect(result.stdout, contains('fmt_status=clean'));
      }, skip: skipReason);

      for (final (subcommand, expectedFirstArgs) in [
        ('tools', {'version', '--version'}),
        ('fmt', {'fmt'}),
        ('validate', {'init', 'validate'}),
        ('tflint', {'--format'}),
      ]) {
        test(
            '$subcommand starts the tools only with ${expectedFirstArgs.join(', ')}',
            () {
          runScript([subcommand]);

          expect(
            sandbox.calls().map((c) => c.args.first).toSet(),
            expectedFirstArgs,
          );
        }, skip: skipReason);

        test(
            '$subcommand runs the tools in a copy without .git, .terraform '
            'or state files, never in the repository', () {
          runScript([subcommand]);

          final calls = sandbox.calls();
          expect(calls, isNotEmpty);
          expect(
            calls.map((c) => c.pwd),
            everyElement(startsWith(p.join(sandbox.tmp, 'tf-static.'))),
          );
          expect(calls.map((c) => c.leaks), everyElement('0'));
        }, skip: skipReason);

        test(
            '$subcommand leaves the repository unchanged and removes its '
            'temporary directory', () {
          final before = sandbox.fixtureSnapshot();

          final result = runScript([subcommand]);

          expect(result.exitCode, 0, reason: '${result.stderr}');
          expect(sandbox.fixtureSnapshot(), before);
          expect(sandbox.leftoverRunnerDirs(sandbox.tmp), isEmpty);
        }, skip: skipReason);
      }

      for (final args in <List<String>>[
        ['plan'],
        ['apply'],
        ['state'],
        ['test'],
        ['import'],
        ['destroy'],
        ['refresh'],
        ['console'],
        ['output'],
        ['workspace'],
        ['login'],
        ['taint'],
        ['force-unlock'],
        [''],
        <String>[],
        ['validate', 'extra'],
      ]) {
        test(
            'exits 2 without starting any binary for arguments '
            '[${args.map((a) => '"$a"').join(' ')}]', () {
          final result = runScript(args);

          expect(result.exitCode, 2);
          expect(result.stderr, contains('usage: tf-static.sh'));
          expect(File(sandbox.log).readAsStringSync(), isEmpty);
          expect(sandbox.leftoverRunnerDirs(sandbox.tmp), isEmpty);
        }, skip: skipReason);
      }
    });

    group('roots', () {
      test(
          'lists backend roots before provider roots and leaves out a '
          'module another directory uses', () {
        final result = runScript(['roots']);

        expect(result.stdout, 'envs/dev\n.\n');
      }, skip: skipReason);
    });

    group('tools', () {
      for (final (manager, relativeDir) in [
        ('asdf', '.asdf/shims'),
        ('mise', '.local/share/mise/shims'),
        ('tfenv', '.tfenv/bin'),
        ('tenv', '.tenv/Terraform/1.9.0'),
      ]) {
        test(
            'reports a $manager version-manager shim as NOT_RUN and never runs it',
            () {
          final shimDir = p.join(sandbox.root, 'shim-home', relativeDir);
          sandbox.installStub(shimDir, 'terraform');

          final result =
              runScript(['tools'], pathDirs: [shimDir, '/usr/bin', '/bin']);

          expect(
            (result.stdout as String).split('\n'),
            containsAll(
                ['terraform=NOT_RUN:$manager', 'terraform_version=unknown']),
          );
          expect(File(sandbox.log).readAsStringSync(), isEmpty);
        }, skip: skipReason);
      }

      test('follows a symlink into an asdf shim and does not run it', () {
        final shim = sandbox.installStub(
          p.join(sandbox.root, 'shim-home', '.asdf', 'shims'),
          'terraform',
        );
        final linkDir = Directory(p.join(sandbox.root, 'link-bin'))
          ..createSync();
        Link(p.join(linkDir.path, 'terraform')).createSync(shim);

        final result = runScript(
          ['tools'],
          pathDirs: [linkDir.path, '/usr/bin', '/bin'],
        );

        expect(result.stdout, contains('terraform=NOT_RUN:asdf\n'));
        expect(File(sandbox.log).readAsStringSync(), isEmpty);
      }, skip: skipReason);

      test('reports NOT_INSTALLED and engine=none when no binary is on PATH',
          () {
        final result = runScript(['tools'], pathDirs: ['/usr/bin', '/bin']);

        expect(
          (result.stdout as String).split('\n'),
          containsAll([
            'terraform=NOT_INSTALLED',
            'tofu=NOT_INSTALLED',
            'tflint=NOT_INSTALLED',
            'engine=none',
          ]),
        );
      },
          skip: skipReason ??
              switch (['terraform', 'tofu', 'tflint'].any(
                (tool) => ['/usr/bin', '/bin']
                    .any((dir) => File(p.join(dir, tool)).existsSync()),
              )) {
                true => 'the host has a terraform, tofu or tflint in '
                    '/usr/bin or /bin',
                false => null,
              });
    });
  });
}
