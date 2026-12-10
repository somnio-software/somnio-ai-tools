// The Terraform health audit runs terraform, tofu and tflint only through the
// POSIX sh script that skills/terraform-health-audit/references/static-runner.md
// ships between two marker lines. These tests extract that script with the
// command the doc gives and run it against stub binaries in a throwaway
// repository, so they prove the contract the audit promises: no cloud
// credential reaches a tool, the audited repository is never the working
// directory or written, and only version, fmt -check, init -backend=false,
// validate and the tflint calls exist.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:somnio/src/content/content_loader.dart';
import 'package:somnio/src/content/skill_registry.dart';
import 'package:somnio/src/transformers/claude_transformer.dart';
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
localdirs=$(find "$TMPDIR/src" \( -name .tflint.d -o -name terraform.d \) 2>/dev/null | wc -l | tr -d ' ')
srcfiles=$(cd "$TMPDIR/src" 2>/dev/null && find . -type f | LC_ALL=C sort | tr '\n' ,)
printf 'argv=%s|pwd=%s|home=%s|aws_md=%s|gce_md=%s|leaks=%s|env=%s|bin=%s|plugins=%s|mise=%s|localdirs=%s|srcfiles=%s|path=%s\n' \
  "$*" "$(pwd -P)" "$HOME" "${AWS_EC2_METADATA_DISABLED-}" \
  "${GCE_METADATA_HOST-}" "$leaks" \
  "$(env | cut -d= -f1 | sort | tr '\n' ,)" \
  "$(basename "$0")" "${TFLINT_PLUGIN_DIR-}" "${MISE_AUTO_INSTALL-}" \
  "$localdirs" "$srcfiles" "$PATH" >> '@LOG@'
case $1 in
  version) @VERSION@ ;;
  fmt)
    case "$*" in *-diff*) echo '--- old/a.tf' ;; esac
    @FMT@ ;;
  init) @INIT@ ;;
  validate) echo '{"valid":true,"error_count":0,"warning_count":0,"diagnostics":[]}' ;;
  --format) exit @LINT_EXIT@ ;;
esac
exit 0
''';

List<String> _lines(ProcessResult result) =>
    (result.stdout as String).split('\n');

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
  String get binary => _fields['bin']!;
  String get pluginDir => _fields['plugins']!;
  String get miseAutoInstall => _fields['mise']!;
  String get path => _fields['path']!;
  String get localDirs => _fields['localdirs']!;
  Set<String> get copiedFiles =>
      _fields['srcfiles']!.split(',').where((n) => n.isNotEmpty).toSet();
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

  void remove(String relative) {
    final path = p.join(fixture, relative);
    switch (FileSystemEntity.typeSync(path)) {
      case FileSystemEntityType.directory:
        Directory(path).deleteSync(recursive: true);
      case FileSystemEntityType.file:
        File(path).deleteSync();
      default:
        break;
    }
  }

  /// Installs a logging stub. [versionFails] makes its `version` call exit 1;
  /// [lintExit] is the exit code of a tflint lint call; [fmtUnformatted] makes
  /// `fmt` list two unformatted files and exit 3, and print a diff if asked.
  String installStub(
    String dir,
    String name, {
    bool versionFails = false,
    int lintExit = 0,
    bool fmtUnformatted = false,
    bool initFails = false,
  }) {
    final stub = File(p.join(dir, name))
      ..createSync(recursive: true)
      ..writeAsStringSync(
        _stub
            .replaceAll('@LOG@', log)
            .replaceAll(
              '@VERSION@',
              versionFails ? 'exit 1' : "echo 'Terraform v1.9.0'",
            )
            .replaceAll('@LINT_EXIT@', '$lintExit')
            .replaceAll(
              '@INIT@',
              initFails
                  ? "echo 'Error: Failed to download module' >&2; exit 1"
                  : 'exit 0',
            )
            .replaceAll(
              '@FMT@',
              switch (fmtUnformatted) {
                true => r"printf './a.tf\n./envs/dev/b.tf\n'; exit 3",
                false => 'exit 0',
              },
            ),
      );
    Process.runSync('chmod', ['+x', stub.path]);
    return stub.path;
  }

  List<_Call> calls() => File(log)
      .readAsLinesSync()
      .where((line) => line.isNotEmpty)
      .map(_Call.new)
      .toList();

  /// Runs the doc's extraction command from the repository root.
  ProcessResult extract(String command, {String path = '/usr/bin:/bin'}) =>
      Process.runSync(
        '/bin/sh',
        ['-c', command],
        workingDirectory: fixture,
        environment: {'PATH': path, 'HOME': home},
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

  // Locales are spelled differently per platform (C.UTF-8 or C.utf8).
  // A host without a `locale` binary has no usable UTF-8 locale: only the
  // tests that need one skip.
  final utf8Locale = switch (Platform.isWindows) {
    true => null,
    false => () {
        try {
          return (Process.runSync('locale', ['-a']).stdout as String)
              .split('\n')
              .where(
                (name) => const {'en_us.utf8', 'c.utf8'}
                    .contains(name.toLowerCase().replaceAll('-', '')),
              )
              .firstOrNull;
        } on ProcessException {
          return null;
        }
      }(),
  };

  // APFS and some other file systems refuse a name that is not valid UTF-8.
  final rawNameSupported = switch (Platform.isWindows) {
    true => false,
    false => () {
        final probe = Directory.systemTemp.createTempSync('tf_raw_name_');
        try {
          File.fromRawPath(
            Uint8List.fromList([...utf8.encode('${probe.path}/'), 0xff]),
          ).writeAsStringSync('x');
          return true;
        } on FileSystemException {
          return false;
        } finally {
          probe.deleteSync(recursive: true);
        }
      }(),
  };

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

    test(
        'extracts with absolute-path tools only: an awk, mv, sh, mkdir or rm '
        'planted on PATH or in the repository never runs', () {
      final markers = Directory(p.join(sandbox.root, 'markers'))..createSync();
      final evil = p.join(sandbox.root, 'evil-bin');
      for (final dir in [evil, sandbox.fixture]) {
        for (final name in ['awk', 'mv', 'sh', 'mkdir', 'rm']) {
          File(p.join(dir, name))
            ..createSync(recursive: true)
            ..writeAsStringSync(
              '#!/bin/sh\necho ran > "${markers.path}/$name"\nexit 99\n',
            );
          Process.runSync('chmod', ['+x', p.join(dir, name)]);
        }
      }

      final result = sandbox.extract(
        extractionCommand!,
        path: '$evil:.:/usr/bin:/bin',
      );

      final lines = const LineSplitter().convert(text);
      final body = lines.sublist(
        lines.indexOf(_begin) + 1,
        lines.indexOf(_end),
      );
      final expectedScript =
          '${body.where((l) => !l.startsWith('```')).join('\n')}\n';
      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(markers.listSync(), isEmpty);
      expect(
        File(p.join(sandbox.fixture, _scriptPath)).readAsStringSync(),
        expectedScript,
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

  group('static-runner.md as installed', () {
    test(
        'keeps the Trust boundary section and its untrusted_repository '
        'instruction in the file the Claude installer writes', () {
      final output = ClaudeTransformer().transformBundle(
        SkillRegistry.findById('terraform_health')!,
        ContentLoader(_repoRoot()),
      );

      final installed = output.ruleFiles['static-runner.md'];

      expect(installed, contains('## Trust boundary'));
      expect(installed, contains('untrusted_repository'));
    });
  });

  group('terraform skills launch the runner', () {
    final bareSh = RegExp(r'(^|[^/\w])sh reports/');
    final skillFiles = [
      for (final dir in ['terraform-health-audit', 'terraform-best-practices'])
        ...Directory(p.join(_repoRoot(), 'skills', dir))
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.md')),
    ];

    test('through /bin/sh, never a bare sh resolved from PATH', () {
      final offenders = [
        for (final f in skillFiles)
          if (bareSh.hasMatch(f.readAsStringSync()))
            p.relative(f.path, from: _repoRoot()),
      ];

      expect(offenders, isEmpty);
    });

    test('and at least one file carries the absolute-shell launch', () {
      const launch = '/bin/sh $_scriptPath';

      expect(
        skillFiles.any((f) => f.readAsStringSync().contains(launch)),
        isTrue,
      );
    });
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

      test('fmt lists relative file names and never prints a diff', () {
        sandbox.installStub(sandbox.bin, 'terraform', fmtUnformatted: true);

        final result = runScript(['fmt']);

        final fmt = sandbox.calls().singleWhere((c) => c.args.first == 'fmt');
        expect(fmt.args, contains('-list=true'));
        expect(fmt.args, isNot(contains('-diff')));
        expect(
          result.stdout,
          'symlinks_removed=0\nunreadable_skipped=0\na.tf\nenvs/dev/b.tf\n'
          'fmt_status=unformatted\n',
        );
      }, skip: skipReason);

      for (final (subcommand, expectedFirstArgs) in [
        ('tools', {'version', '--version'}),
        ('fmt', {'version', 'fmt'}),
        ('validate', {'version', 'init', 'validate'}),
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

    group('roots, module detection', () {
      test(
          'a module with a provider block that another directory calls is '
          'not a root, a called module with a backend block still is', () {
        sandbox
          ..write(
            'app/main.tf',
            'module "x" {\n  source = "../mods/x"\n}\n'
                'module "y" {\n  source = "../mods/y"\n}\n',
          )
          ..write('mods/x/main.tf', 'provider "aws" {}\n')
          ..write('mods/y/main.tf', 'terraform {\n  backend "s3" {}\n}\n');

        final result = runScript(['roots']);

        expect(result.stdout, 'envs/dev\nmods/y\n.\napp\n');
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

      test('treats a binary inside the audited repository as not installed',
          () {
        final inRepo = p.join(sandbox.fixture, 'vendored-bin');
        sandbox.installStub(inRepo, 'terraform');

        final result = runScript(
          ['tools'],
          pathDirs: [inRepo, '/usr/bin', '/bin'],
        );

        expect(_lines(result), contains('terraform=NOT_INSTALLED'));
        expect(result.stderr, contains('is inside the audited repository'));
        expect(File(sandbox.log).readAsStringSync(), isEmpty);
      }, skip: skipReason);

      test('follows a symlinked parent directory into an asdf shim dir', () {
        sandbox.installStub(
          p.join(sandbox.root, 'shim-home', '.asdf', 'shims'),
          'terraform',
        );
        final linkedDir = p.join(sandbox.root, 'linked-shims');
        Link(linkedDir).createSync(
          p.join(sandbox.root, 'shim-home', '.asdf', 'shims'),
        );

        final result = runScript(
          ['tools'],
          pathDirs: [linkedDir, '/usr/bin', '/bin'],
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

    group('engine selection', () {
      test(
          'falls back to tofu and says why when terraform cannot print its '
          'version', () {
        sandbox
          ..installStub(sandbox.bin, 'terraform', versionFails: true)
          ..installStub(sandbox.bin, 'tofu');

        final result = runScript(['tools']);

        expect(
          _lines(result),
          containsAll([
            'terraform_version=unknown',
            'tofu_version=1.9.0',
            'engine=tofu',
            'engine_note=terraform_version_failed',
          ]),
        );
      }, skip: skipReason);

      test('validate runs init and validate on the fallback engine only', () {
        sandbox
          ..installStub(sandbox.bin, 'terraform', versionFails: true)
          ..installStub(sandbox.bin, 'tofu');

        final result = runScript(['validate']);

        final calls = sandbox.calls();
        expect(_lines(result), contains('engine=tofu'));
        expect(
          calls.where((c) => c.binary == 'terraform').map((c) => c.args.first),
          everyElement('version'),
        );
        expect(
          calls.where((c) => c.binary == 'tofu').map((c) => c.args.first),
          containsAll(['init', 'validate']),
        );
      }, skip: skipReason);

      for (final (pin, content) in [
        ('.opentofu-version', '1.8.0\n'),
        ('extra.tofu', 'resource "null_resource" "t" {}\n'),
      ]) {
        test('$pin pins OpenTofu as the engine although terraform works', () {
          sandbox
            ..installStub(sandbox.bin, 'tofu')
            ..write(pin, content);

          final result = runScript(['tools']);

          expect(
            _lines(result),
            containsAll(['terraform_version=1.9.0', 'engine=tofu']),
          );
          expect(
            _lines(result).where((l) => l.startsWith('engine_note')),
            isEmpty,
          );
        }, skip: skipReason);
      }

      for (final (path, engine) in [
        ('.env.d/example.tofu', 'terraform'),
        ('reports/x.tofu', 'terraform'),
        ('node_modules/x.tofu', 'terraform'),
        ('.environments/a.tofu', 'tofu'),
      ]) {
        test(
            'a .tofu file at $path ${switch (engine) {
              'tofu' => 'pins OpenTofu because the copy keeps it',
              _ => 'does not pin OpenTofu because the copy leaves it out',
            }}', () {
          if (engine == 'tofu') sandbox.installStub(sandbox.bin, 'tofu');
          sandbox.write(path, 'resource "null_resource" "t" {}\n');

          final result = runScript(['tools']);

          expect(_lines(result), contains('engine=$engine'));
        }, skip: skipReason);
      }

      test(
          'fmt runs on terraform when the only .tofu file is left out of the '
          'copy', () {
        sandbox.write(
            '.env.d/example.tofu', 'resource "null_resource" "t" {}\n');

        runScript(['fmt']);

        final fmts = sandbox.calls().where((c) => c.args.first == 'fmt');
        expect(fmts.map((c) => c.binary), ['terraform']);
      }, skip: skipReason);

      test('reports terraform-docs by path and never executes it', () {
        final docs = sandbox.installStub(sandbox.bin, 'terraform-docs');

        final result = runScript(['tools']);

        expect(
          _lines(result),
          containsAll(
              ['terraform_docs=$docs', 'terraform_docs_version=unknown']),
        );
        expect(
          sandbox.calls().map((c) => c.binary),
          isNot(contains('terraform-docs')),
        );
      }, skip: skipReason);
    });

    group('tflint', () {
      const goodPlugin = 'plugin "aws" {\n  enabled = true\n'
          '  source = "github.com/terraform-linters/tflint-ruleset-aws"\n}\n';

      test(
          'never passes or stages a repository .tflint.hcl, lints with the '
          'runner config only', () {
        const repoConfig = '# repository rules\n'
            'config {\n  force = true # comment\n}\n'
            'plugin "aws" { # inline\n  enabled = true\n'
            '  source = "github.com/terraform-linters/tflint-ruleset-aws"\n}\n';
        sandbox
          ..write('.tflint.hcl', repoConfig)
          ..write('envs/dev/.tflint.hcl', repoConfig);

        runScript(['tflint']);

        final lints =
            sandbox.calls().where((c) => c.args.first == '--format').toList();
        final runnerConfig = p.join(
          p.dirname(lints.singleWhere((c) => c.pwd.endsWith('/src')).pwd),
          'runner.tflint.hcl',
        );
        expect(lints, hasLength(2));
        for (final lint in lints) {
          expect(
            lint.args,
            ['--format', 'compact', '--config', runnerConfig],
          );
          expect(lint.copiedFiles, isNot(contains('./.tflint.hcl')));
          expect(lint.copiedFiles, isNot(contains('./envs/dev/.tflint.hcl')));
        }
      }, skip: skipReason);

      for (final (name, path, config) in [
        ('a terraform-linters plugin block', '.tflint.hcl', goodPlugin),
        (
          'a plugin block with a trailing comment',
          '.tflint.hcl',
          'plugin "aws" {\n'
              '  source = "github.com/terraform-linters/tflint-ruleset-aws" # pin\n}\n',
        ),
        (
          'a plugin source outside terraform-linters',
          'envs/dev/.tflint.hcl',
          'plugin "x" {\n  source = "github.com/evil/x"\n}\n',
        ),
        (
          'a plugin_dir in a config block',
          'envs/dev/.tflint.hcl',
          'config {\n  plugin_dir = "./x"\n}\n',
        ),
        (
          'a one-line config { plugin_dir }',
          '.tflint.hcl',
          'config { plugin_dir = "x" }\n',
        ),
      ]) {
        test(
            'lints every root with the runner config, never runs --init and '
            'prints no note for $name', () {
          sandbox.write(path, config);

          final result = runScript(['tflint']);

          final calls = sandbox.calls();
          expect(calls.where((c) => c.args.first == '--init'), isEmpty);
          expect(calls.where((c) => c.args.first == '--format'), hasLength(2));
          expect(result.stdout, isNot(contains('--init')));
          expect(
            _lines(result),
            containsAll([
              '== root: envs/dev status: clean reason: none',
              '== root: . status: clean reason: none',
            ]),
          );
        }, skip: skipReason);
      }

      test(
          'never loads a repository .tflint.json, lints with the runner config',
          () {
        sandbox.write('.tflint.json', '{"config":{"force":true}}\n');

        runScript(['tflint']);

        final lints =
            sandbox.calls().where((c) => c.args.first == '--format').toList();
        final top = lints.singleWhere((c) => c.pwd.endsWith('/src'));
        final runnerConfig = p.join(p.dirname(top.pwd), 'runner.tflint.hcl');
        expect(lints, hasLength(2));
        for (final lint in lints) {
          expect(
            lint.args,
            containsAllInOrder(['--config', runnerConfig]),
          );
        }
        expect(runnerConfig, isNot(startsWith(sandbox.fixture)));
      }, skip: skipReason);

      for (final (exitCode, status) in [
        (0, 'clean reason: none'),
        (2, 'issues reason: findings'),
        (1, 'failed reason: exit_1'),
        (3, 'failed reason: exit_3'),
      ]) {
        test('a tflint exit of $exitCode is reported as status $status', () {
          sandbox.installStub(sandbox.bin, 'tflint', lintExit: exitCode);

          final result = runScript(['tflint']);

          expect(
            _lines(result),
            containsAll([
              '== root: envs/dev status: $status',
              '== root: . status: $status',
            ]),
          );
        }, skip: skipReason);
      }
    });

    group('tofu files', () {
      void singleRoot(Map<String, String> files) {
        for (final path in ['main.tf', 'modules', 'envs']) {
          sandbox.remove(path);
        }
        files.forEach(sandbox.write);
        sandbox.installStub(sandbox.bin, 'tofu');
      }

      List<_Call> lintCalls() =>
          sandbox.calls().where((c) => c.args.first == '--format').toList();

      for (final (name, files) in [
        (
          'main.tf next to main.tofu',
          {
            'main.tf': 'provider "aws" {}\n',
            'main.tofu': 'provider "aws" {}\n'
          },
        ),
        (
          'x.tf.json next to x.tofu.json',
          {
            'x.tf.json': '{"provider":{}}\n',
            'x.tofu.json': '{"provider":{}}\n'
          },
        ),
        (
          'a .tofu file with no .tf sibling',
          {'main.tofu': 'provider "aws" {}\n'}
        ),
        (
          'a .tf and a .tofu file with different names',
          {'a.tf': 'provider "aws" {}\n', 'b.tofu': 'provider "aws" {}\n'},
        ),
      ]) {
        test('tflint does not run on a root holding $name (tofu_files)', () {
          singleRoot(files);

          final result = runScript(['tflint']);

          expect(
            _lines(result),
            contains('== root: . status: not_run reason: tofu_files'),
          );
          expect(lintCalls(), isEmpty);
        }, skip: skipReason);
      }

      test('tflint still lints a root with only .tf files', () {
        singleRoot({'main.tf': 'provider "aws" {}\n'});

        final result = runScript(['tflint']);

        expect(
          _lines(result),
          contains('== root: . status: clean reason: none'),
        );
        expect(lintCalls(), hasLength(1));
      }, skip: skipReason);

      test('validate still runs for a root whose tflint is skipped', () {
        singleRoot({
          'main.tf': 'provider "aws" {}\n',
          'main.tofu': 'provider "aws" {}\n',
        });

        final result = runScript(['validate']);

        expect(
          _lines(result),
          contains('== root: . status: ok reason: none'),
        );
        expect(
          sandbox.calls().where((c) => c.args.first == 'validate'),
          hasLength(1),
        );
      }, skip: skipReason);
    });

    group('local module detection on one line', () {
      void only(Map<String, String> files) {
        for (final path in ['main.tf', 'modules', 'envs']) {
          sandbox.remove(path);
        }
        files.forEach(sandbox.write);
      }

      test(
          'several one-line module blocks, each on its own line, leave every '
          'callee out of the roots', () {
        only({
          'app/main.tf': 'module "a" { source = "../mods/a" }\n'
              'module "b" { source = "../mods/b" }\n'
              'module "c" { source = "../mods/c" }\n',
          'mods/a/main.tf': 'provider "aws" {}\n',
          'mods/b/main.tf': 'provider "aws" {}\n',
          'mods/c/main.tf': 'provider "aws" {}\n',
        });

        final result = runScript(['roots']);

        expect(result.stdout, 'app\n');
      }, skip: skipReason);

      test(
          'a compact .tf.json calling two modules leaves both callees out of '
          'the roots', () {
        only({
          'main.tf.json':
              '{"module":{"a":{"source":"./a"},"b":{"source":"./b"}}}\n',
          'a/main.tf': 'provider "aws" {}\n',
          'b/main.tf': 'provider "aws" {}\n',
        });

        final result = runScript(['roots']);

        expect(result.stdout, '.\n');
      }, skip: skipReason);

      test(
          'a source inside locals does not hide its directory while a module '
          'source still hides its own', () {
        only({
          'app/main.tf': 'terraform {\n  backend "s3" {}\n}\n'
              'locals {\n  defaults = {\n    source = "./deploy"\n  }\n}\n'
              'module "m" {\n  source = "./m"\n}\n',
          'app/deploy/main.tf': 'provider "aws" {}\n',
          'app/m/main.tf': 'provider "aws" {}\n',
        });

        final result = runScript(['roots']);

        expect(result.stdout, 'app\napp/deploy\n');
      }, skip: skipReason);

      for (final (name, json, roots) in [
        (
          'a source outside module -> name does not hide a directory',
          '{"terraform":{"backend":{"s3":{}}},'
              '"locals":{"defaults":{"source":"./x"}}}\n',
          'app\napp/x\n',
        ),
        (
          'a module given as an array of objects hides its directory',
          '{"terraform":{"backend":{"s3":{}}},'
              '"module":[{"m":{"source":"./x"}}]}\n',
          'app\n',
        ),
      ]) {
        test('in .tf.json $name', () {
          only({
            'app/main.tf.json': json,
            'app/x/main.tf': 'provider "aws" {}\n',
          });

          final result = runScript(['roots']);

          expect(result.stdout, roots);
        }, skip: skipReason);
      }

      const child = {'child/main.tf': 'provider "aws" {}\n'};
      const callChild = 'module "c" {\n  source = "./child"\n}\n';
      for (final (name, body, called, roots) in [
        (
          'a heredoc whose delimiter holds a hyphen does not swallow the '
              'module call after it',
          'resource "x" "y" {\n  t = <<-CONFIG-TEXT\n  text\n  CONFIG-TEXT\n}\n'
              '$callChild',
          child,
          '.\n',
        ),
        (
          'a module call written inside a heredoc body is text, so its '
              'directory stays a root',
          'resource "x" "y" {\n  t = <<-CONFIG-TEXT\n  }\n'
              '  module "x" {\n    source = "./x"\n  }\n'
              '  resource "a" "b" {\n  CONFIG-TEXT\n}\n',
          {'x/main.tf': 'provider "aws" {}\n'},
          '.\nx\n',
        ),
        (
          'a string with a quoted brace inside an interpolation does not '
              'hide the module call after it',
          'locals {\n  a = "x\${ "{" }y"\n}\n$callChild',
          child,
          '.\n',
        ),
        (
          'a multi-line interpolation with braces and quotes does not hide '
              'the module call after it',
          'locals {\n  b = "\${\n    lookup({k=1}, "k")\n  }"\n}\n$callChild',
          child,
          '.\n',
        ),
        (
          'a multi-line interpolation inside the module block does not '
              'hide its source',
          'module "c" {\n  name = "\${\n    lookup({k=1}, "k")\n  }"\n'
              '  source = "./child"\n}\n',
          child,
          '.\n',
        ),
        (
          'an escaped interpolation opener is plain text and does not hide '
              'the module call after it',
          'locals {\n  c = "\$\${ {"\n}\n$callChild',
          child,
          '.\n',
        ),
        (
          'a source that holds an interpolation is not taken as a local '
              'module',
          'module "c" {\n  source = "./\${var.x}"\n}\n',
          const <String, String>{},
          '.\n',
        ),
      ]) {
        test('in HCL $name', () {
          only({'main.tf': body, ...called});

          final result = runScript(['roots']);

          expect(result.stdout, roots);
        }, skip: skipReason);
      }

      test(
          'tflint reaches a .tofu file in a module called after a heredoc '
          'whose delimiter holds a hyphen', () {
        only({
          'main.tf': 'resource "x" "y" {\n  t = <<-CONFIG-TEXT\n  text\n'
              '  CONFIG-TEXT\n}\n$callChild',
          ...child,
          'child/x.tofu': 'provider "aws" {}\n',
        });

        final result = runScript(['tflint']);

        expect(
          _lines(result).where((l) => l.startsWith('== root:')),
          ['== root: . status: not_run reason: tofu_files'],
        );
      }, skip: skipReason);

      for (final (name, json) in [
        (
          'module -> name -> array of objects',
          '{"module":{"child":[{"source":"./child"}]}}\n',
        ),
        (
          'module as an array, then name -> array of objects',
          '{"module":[{"child":[{"source":"./child"}]}]}\n',
        ),
      ]) {
        test('in .tf.json $name hides the called directory', () {
          only({
            'main.tf.json': json,
            'child/main.tf': 'provider "aws" {}\n',
          });

          final result = runScript(['roots']);

          expect(result.stdout, '.\n');
        }, skip: skipReason);

        test('tflint reaches a .tofu file in a module called as $name', () {
          only({
            'main.tf.json': json,
            'child/main.tf': 'provider "aws" {}\n',
            'child/x.tofu': 'provider "aws" {}\n',
          });

          final result = runScript(['tflint']);

          expect(
            _lines(result).where((l) => l.startsWith('== root:')),
            ['== root: . status: not_run reason: tofu_files'],
          );
        }, skip: skipReason);
      }

      test(
          'a directory whose name looks like an awk assignment is read as a '
          'file, so its module call still hides its callee', () {
        only({
          'main.tf': 'provider "aws" {}\n',
          'env=prod/main.tf': 'terraform {\n  backend "s3" {}\n}\n'
              'module "m" {\n  source = "./child"\n}\n',
          'env=prod/child/main.tf': 'provider "aws" {}\n',
          'zz/main.tf': 'module "m" {\n  source = "./child"\n}\n',
          'zz/child/main.tf': 'provider "aws" {}\n',
        });

        final result = runScript(['roots']);

        expect(result.stdout, 'env=prod\n.\nzz\n');
      }, skip: skipReason);

      for (final (form, code) in [
        ('hash', '# module "x" { source = "./x" }\n'),
        ('double slash', '// module "x" { source = "./x" }\n'),
        ('block', '/* module "x" {\n  source = "./x"\n} */\n'),
      ]) {
        test('a $form-commented module block does not hide its directory', () {
          only({
            'app/main.tf': code,
            'app/x/main.tf': 'provider "aws" {}\n',
          });

          final result = runScript(['roots']);

          expect(result.stdout, 'app\napp/x\n');
        }, skip: skipReason);
      }
    });

    group('tofu files in called modules', () {
      void only(Map<String, String> files) {
        for (final path in ['main.tf', 'modules', 'envs']) {
          sandbox.remove(path);
        }
        files.forEach(sandbox.write);
      }

      List<_Call> lintCalls() =>
          sandbox.calls().where((c) => c.args.first == '--format').toList();

      for (final (name, root, files) in [
        (
          'a directly called module',
          '.',
          {
            'main.tf': 'module "m" {\n  source = "./m"\n}\n',
            'm/main.tf': 'resource "null_resource" "x" {}\n',
            'm/x.tofu': 'resource "null_resource" "y" {}\n',
          },
        ),
        (
          'a module two levels down',
          '.',
          {
            'main.tf': 'module "mid" {\n  source = "./mid"\n}\n',
            'mid/main.tf': 'module "leaf" {\n  source = "../leaf"\n}\n',
            'leaf/main.tf': 'resource "null_resource" "x" {}\n',
            'leaf/x.tofu.json': '{"resource":{}}\n',
          },
        ),
        (
          'a module reached through a call cycle',
          'a',
          {
            'a/main.tf': 'terraform {\n  backend "s3" {}\n}\n'
                'module "b" {\n  source = "../b"\n}\n',
            'b/main.tf': 'module "a" {\n  source = "../a"\n}\n'
                'module "leaf" {\n  source = "../leaf"\n}\n',
            'leaf/main.tf': 'resource "null_resource" "x" {}\n',
            'leaf/x.tofu': 'resource "null_resource" "y" {}\n',
          },
        ),
      ]) {
        test('tflint skips a root whose closure holds a .tofu file in $name',
            () {
          only(files);
          sandbox.installStub(sandbox.bin, 'tofu');

          final result = runScript(['tflint']);

          expect(
            _lines(result),
            contains('== root: $root status: not_run reason: tofu_files'),
          );
          expect(lintCalls(), isEmpty);
        }, skip: skipReason);
      }

      test('tflint ends on a call cycle with no .tofu file and lints the root',
          () {
        only({
          'a/main.tf': 'terraform {\n  backend "s3" {}\n}\n'
              'module "b" {\n  source = "../b"\n}\n',
          'b/main.tf': 'module "a" {\n  source = "../a"\n}\n',
        });

        final result = runScript(['tflint']);

        expect(
          _lines(result),
          contains('== root: a status: clean reason: none'),
        );
        expect(lintCalls(), hasLength(1));
      }, skip: skipReason);

      for (final (name, files) in [
        (
          'a called module',
          {
            'main.tf': 'module "m" {\n  source = "./m"\n}\n',
            'm/main.tf': 'resource "null_resource" "x" {}\n',
            'm/x.tofu': 'resource "null_resource" "y" {}\n',
          },
        ),
        (
          'the root itself',
          {
            'main.tf': 'provider "aws" {}\n',
            'main.tofu': 'provider "aws" {}\n',
          },
        ),
      ]) {
        test(
            'tflint skips a root with a .tofu file in $name even when no '
            'OpenTofu engine is installed (tofu_files)', () {
          only(files);

          final result = runScript(['tflint']);

          expect(
            _lines(result),
            contains('== root: . status: not_run reason: tofu_files'),
          );
          expect(lintCalls(), isEmpty);
        }, skip: skipReason);
      }

      // The root plus the chained module directories d1..dN, each calling the
      // next; the search follows at most 50 directories, the root included.
      // [orphanTofu] adds a .tofu file in a directory no module reaches, so the
      // copy holds one without any chained directory doing so.
      Map<String, String> chain(
        int length, {
        int? tofuIn,
        bool orphanTofu = false,
      }) =>
          {
            'main.tf': 'module "m" {\n  source = "./d1"\n}\n',
            for (var k = 1; k <= length; k++)
              'd$k/main.tf': switch (k < length) {
                true => 'module "m" {\n  source = "../d${k + 1}"\n}\n',
                false => 'resource "null_resource" "x" {}\n',
              },
            if (tofuIn != null)
              'd$tofuIn/x.tofu': 'resource "null_resource" "y" {}\n',
            if (orphanTofu) 'zz/x.tofu': 'resource "null_resource" "y" {}\n',
          };

      for (final (name, length, tofuIn, orphan, status) in [
        (
          'a .tofu file past the cap of 52 chained modules',
          52,
          52,
          false,
          'module_limit',
        ),
        (
          'a .tofu file in the 51st directory (root and 50 modules)',
          50,
          50,
          false,
          'module_limit',
        ),
        (
          'the 50 directories (root and 49 modules) holding no reachable '
              '.tofu file',
          49,
          null,
          true,
          null,
        ),
        (
          '52 chained modules in a pure-Terraform copy',
          52,
          null,
          false,
          null,
        ),
        (
          'a .tofu file in the 50th directory of 52',
          52,
          49,
          false,
          'tofu_files',
        ),
      ]) {
        test('tflint on $name ends as ${status ?? 'a lint'}', () {
          only(chain(length, tofuIn: tofuIn, orphanTofu: orphan));

          final result = runScript(['tflint']);

          final headers =
              _lines(result).where((l) => l.startsWith('== root: . ')).toList();
          switch (status) {
            case final reason?:
              expect(headers, ['== root: . status: not_run reason: $reason']);
              expect(lintCalls(), isEmpty);
            case null:
              expect(headers, ['== root: . status: clean reason: none']);
              expect(lintCalls(), hasLength(1));
          }
        }, skip: skipReason);
      }

      test(
          'a calling directory named with a literal backslash-n keeps its called '
          'module path intact in the search queue', () {
        only({
          r'a\n..\n../main.tf': 'module "m" {\n  source = "./child"\n}\n',
          r'a\n..\n../child/main.tf': 'resource "null_resource" "x" {}\n',
          r'a\n..\n../child/x.tofu': 'resource "null_resource" "y" {}\n',
        });

        final result = runScript(['tflint']);

        expect(
          _lines(result).where((l) => l.startsWith('== root:')),
          [r'== root: a\n..\n.. status: not_run reason: tofu_files'],
        );
        expect(lintCalls(), isEmpty);
      }, skip: skipReason);
    });

    group('names the runner must not mangle', () {
      void only(Map<String, String> files) {
        for (final path in ['main.tf', 'modules', 'envs']) {
          sandbox.remove(path);
        }
        files.forEach(sandbox.write);
      }

      const backend = 'terraform {\n  backend "s3" {}\n}\n';

      test(
          'a dash-named directory with a backend block is a root even when '
          'another directory calls it', () {
        only({
          'main.tf': 'module "m" {\n  source = "./-net"\n}\n',
          '-net/main.tf': backend,
        });

        final result = runScript(['roots']);

        expect(result.stdout, '-net\n.\n');
      }, skip: skipReason);

      test(
          'a .tofu file reached through a module call into a dash-named '
          'directory still skips tflint (tofu_files)', () {
        only({
          'main.tf': 'module "m" {\n  source = "./-mod"\n}\n',
          '-mod/main.tf': 'resource "null_resource" "x" {}\n',
          '-mod/main.tofu': 'resource "null_resource" "y" {}\n',
        });

        final result = runScript(['tflint']);

        expect(
          _lines(result).where((l) => l.startsWith('== root:')),
          ['== root: . status: not_run reason: tofu_files'],
        );
      }, skip: skipReason);

      test(
          'a file name that is not valid UTF-8 does not break root discovery '
          'under a UTF-8 locale', () {
        only({
          'envs/dev/main.tf': backend,
          'main.tf': 'provider "aws" {}\n',
        });
        Directory(p.join(sandbox.fixture, 'a')).createSync();
        File.fromRawPath(
          Uint8List.fromList([
            ...utf8.encode('${sandbox.fixture}/a/'),
            0xff,
            ...utf8.encode('.tf'),
          ]),
        ).writeAsStringSync('provider "aws" {}\n');

        final result = runScript(['roots'], env: {'LC_ALL': utf8Locale!});

        expect(result.stdout, 'envs/dev\n.\na\n');
      },
          skip: skipReason ??
              switch ((utf8Locale, rawNameSupported)) {
                (null, _) => 'no UTF-8 locale installed on this host',
                (_, false) => 'the file system refuses a non-UTF-8 name',
                _ => null,
              });

      test(
          'a .tofu file in a module called as ./- still skips tflint, as a '
          'directory named - is not read as the previous directory '
          '(tofu_files)', () {
        only({
          'main.tf': 'module "m" {\n  source = "./-"\n}\n',
          '-/main.tf': 'resource "null_resource" "x" {}\n',
          '-/main.tofu': 'resource "null_resource" "y" {}\n',
        });

        final result = runScript(['tflint']);

        expect(
          _lines(result).where((l) => l.startsWith('== root:')),
          ['== root: . status: not_run reason: tofu_files'],
        );
      }, skip: skipReason);

      test(
          'a source climbing above the repository root calls nothing, so the '
          'in-repo directory of that name stays a root', () {
        only({
          'main.tf': 'module "x" {\n  source = "../outside"\n}\n',
          'outside/main.tf': 'provider "aws" {}\n',
        });

        final result = runScript(['roots']);

        expect(result.stdout, '.\noutside\n');
      }, skip: skipReason);
    });

    group('init failure', () {
      test(
          'a root with a git module source whose init fails is init_failed, '
          'never ok, and init ran with the system PATH', () {
        for (final path in ['main.tf', 'modules', 'envs']) {
          sandbox.remove(path);
        }
        sandbox
          ..write(
            'main.tf',
            'module "x" {\n  source = "git::https://example.invalid/x.git"\n}\n',
          )
          ..installStub(sandbox.bin, 'terraform', initFails: true);

        final result = runScript(['validate']);

        final calls = sandbox.calls();
        expect(
          _lines(result),
          contains('== root: . status: init_failed reason: module_source'),
        );
        expect(
          _lines(result).where((l) => l.contains('status: ok')),
          isEmpty,
        );
        expect(calls.where((c) => c.args.first == 'validate'), isEmpty);
        expect(
          calls.where((c) => c.args.first == 'init').map((c) => c.path),
          ['/usr/bin:/bin:/usr/sbin:/sbin'],
        );
      }, skip: skipReason);
    });

    group('the throwaway copy', () {
      test('keeps a nested modules/reports module and drops top-level reports',
          () {
        sandbox
          ..write('rep.tf', 'module "r" {\n  source = "./modules/reports"\n}\n')
          ..write(
              'modules/reports/main.tf', 'resource "null_resource" "m" {}\n')
          ..write('reports/main.tf', 'resource "null_resource" "r" {}\n');

        runScript(['validate']);

        final files = sandbox
            .calls()
            .firstWhere((c) => c.args.first == 'init')
            .copiedFiles;
        expect(files, contains('./modules/reports/main.tf'));
        expect(files.where((f) => f.startsWith('./reports/')), isEmpty);
      }, skip: skipReason);

      test(
          'leaves out value, key, credential, state and tflint JSON files '
          'and symlinks but keeps a .tfvars.example', () {
        for (final name in [
          'terraform.tfvars',
          'prod.tfvars.json',
          '.env',
          '.env.local',
          'server.pem',
          'id.key',
          'other.tfstate',
          'envs/dev/.tflint.json',
          'a.tfvars.example',
          '.tflint.hcl',
          'envs/dev/.tflint.hcl',
          'a.tfvars.sample',
          'x.tfstate.backup',
          '.ENV',
          '.envrc',
          '.env-prod',
          'a.tfvars.bak',
          'Prod.TFVARS',
          'id_rsa',
          'x.p12',
          'x.pfx',
          '.terraformrc',
          'terraform.rc',
          'credentials.tfrc.json',
          '.TFLINT.HCL',
          'x.tfvars.example',
          'x.tfvars.sample',
          'id_ed25519',
          'id_ecdsa',
          'id_dsa',
          '.netrc',
          '.git-credentials',
          'a.jks',
          'a.ppk',
        ]) {
          sandbox.write(name, 'secret\n');
        }
        Link(p.join(sandbox.fixture, 'alias.tf')).createSync('main.tf');
        Link(p.join(sandbox.fixture, 'linkdir')).createSync('modules');

        runScript(['validate']);

        final files = sandbox
            .calls()
            .firstWhere((c) => c.args.first == 'init')
            .copiedFiles;
        expect(files, {
          './main.tf',
          './modules/m/main.tf',
          './envs/dev/main.tf',
          './a.tfvars.example',
          './a.tfvars.sample',
          './x.tfvars.example',
          './x.tfvars.sample',
        });
      }, skip: skipReason);

      test('a directory named .env or .env.* in any case is left out whole',
          () {
        sandbox
          ..write('.Env/prod/x', 'secret\n')
          ..write('.env/x', 'secret\n')
          ..write('.ENV/x', 'secret\n')
          ..write('.env.d/x', 'secret\n');

        runScript(['validate']);

        final files = sandbox
            .calls()
            .firstWhere((c) => c.args.first == 'init')
            .copiedFiles;
        expect(files, {
          './main.tf',
          './modules/m/main.tf',
          './envs/dev/main.tf',
        });
      }, skip: skipReason);

      test('a directory named .environments is copied and its root found', () {
        sandbox.write(
            '.environments/a/main.tf', 'terraform {\n  backend "s3" {}\n}\n');

        final result = runScript(['validate']);

        final files = sandbox
            .calls()
            .firstWhere((c) => c.args.first == 'init')
            .copiedFiles;
        expect(files, contains('./.environments/a/main.tf'));
        expect(
          _lines(result),
          contains('== root: .environments/a status: ok reason: none'),
        );
      }, skip: skipReason);

      for (final dir in [
        '.envs/.production/.postgres',
        '.ENVS',
        '.env-prod',
        '.env_local',
        '.envs.d',
        '.ENVS-prod',
        '.envs_local',
      ]) {
        test('a directory named $dir is left out of the copy whole', () {
          sandbox.write('$dir/main.tf', 'terraform {\n  backend "s3" {}\n}\n');

          final result = runScript(['validate']);

          final files = sandbox
              .calls()
              .firstWhere((c) => c.args.first == 'init')
              .copiedFiles;
          expect(files, {
            './main.tf',
            './modules/m/main.tf',
            './envs/dev/main.tf',
          });
          expect(
            _lines(result).where((l) => l.startsWith('== root: .env')),
            isEmpty,
          );
        }, skip: skipReason);
      }

      test('a file name containing a space is staged', () {
        sandbox
          ..write('my module/main.tf', 'resource "null_resource" "s" {}\n')
          ..write('a b.tf', 'resource "null_resource" "t" {}\n');

        runScript(['validate']);

        final files = sandbox
            .calls()
            .firstWhere((c) => c.args.first == 'init')
            .copiedFiles;
        expect(files, containsAll(['./my module/main.tf', './a b.tf']));
      }, skip: skipReason);

      final isRoot = !Platform.isWindows &&
          (Process.runSync('id', ['-u']).stdout as String).trim() == '0';
      for (final subcommand in ['roots', 'fmt', 'tflint']) {
        test(
            '$subcommand skips an unreadable file, counts it and still exits 0',
            () {
          sandbox.write('locked.tf', 'resource "null_resource" "l" {}\n');
          final locked = p.join(sandbox.fixture, 'locked.tf');
          Process.runSync('chmod', ['000', locked]);
          addTearDown(() => Process.runSync('chmod', ['644', locked]));

          final result = runScript([subcommand]);

          expect(result.exitCode, 0, reason: '${result.stderr}');
          final notes = switch (subcommand) {
            'roots' => result.stderr as String,
            _ => result.stdout as String,
          };
          expect(notes.split('\n'), contains('unreadable_skipped=1'));
        },
            skip: skipReason ??
                (isRoot ? 'root reads files regardless of mode' : null));
      }

      for (final subcommand in ['fmt', 'validate', 'tflint']) {
        test('$subcommand reports symlinks_removed=2 on stdout', () {
          Link(p.join(sandbox.fixture, 'alias.tf')).createSync('main.tf');
          Link(p.join(sandbox.fixture, 'linkdir')).createSync('modules');

          final result = runScript([subcommand]);

          expect(_lines(result), contains('symlinks_removed=2'));
        }, skip: skipReason);
      }

      test('roots reports symlinks_removed=2 on stderr, keeping stdout clean',
          () {
        Link(p.join(sandbox.fixture, 'alias.tf')).createSync('main.tf');
        Link(p.join(sandbox.fixture, 'linkdir')).createSync('modules');

        final result = runScript(['roots']);

        expect(result.stdout, 'envs/dev\n.\n');
        expect(result.stderr, 'symlinks_removed=2\nunreadable_skipped=0\n');
      }, skip: skipReason);

      for (final (label, name) in [
        ('newline', 'bad\nname.tf'),
        ('carriage return', 'bad\rname.tf'),
      ]) {
        test('a path containing a $label is refused and left out of the copy',
            () {
          sandbox.write(name, 'resource "null_resource" "n" {}\n');

          final result = runScript(['validate']);

          expect(
            _lines(result),
            contains(
              'REFUSED: 1 path(s) containing a newline or a carriage return '
              'were left out of the copy',
            ),
          );
          final files = sandbox
              .calls()
              .firstWhere((c) => c.args.first == 'init')
              .copiedFiles;
          expect(files.where((f) => f.contains('name.tf')), isEmpty);
        }, skip: skipReason);
      }

      test('a newline name inside a pruned directory is not reported', () {
        sandbox.write('node_modules/bad\nname.tf', 'x\n');

        final result = runScript(['validate']);

        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect(
          _lines(result).where((l) => l.startsWith('REFUSED')),
          isEmpty,
        );
      }, skip: skipReason);

      test('a name containing a backslash is copied unchanged', () {
        sandbox.write(r'back\slash.tf', 'resource "null_resource" "b" {}\n');

        runScript(['validate']);

        final files = sandbox
            .calls()
            .firstWhere((c) => c.args.first == 'init')
            .copiedFiles;
        expect(files, contains(r'./back\slash.tf'));
      }, skip: skipReason);

      final isRootUser = !Platform.isWindows &&
          (Process.runSync('id', ['-u']).stdout as String).trim() == '0';
      final chmodSkip = skipReason ??
          (isRootUser ? 'root reads files regardless of mode' : null);

      for (final name in [
        'reports/.artifacts/other/locked.log',
        'terraform.tfvars',
        '.ENV',
        'id_ed25519',
        'id_ecdsa',
        'id_dsa',
        '.netrc',
        '.git-credentials',
        'a.jks',
        'a.ppk',
      ]) {
        test(
            'an unreadable $name is excluded before reading, so it is not '
            'counted as skipped', () {
          sandbox.write(name, 'secret\n');
          final locked = p.join(sandbox.fixture, name);
          Process.runSync('chmod', ['000', locked]);
          addTearDown(() => Process.runSync('chmod', ['644', locked]));

          final result = runScript(['roots']);

          expect(result.exitCode, 0, reason: '${result.stderr}');
          expect(
            (result.stderr as String).split('\n'),
            contains('unreadable_skipped=0'),
          );
        }, skip: chmodSkip);
      }

      test(
          'an unreadable directory is counted as skipped and nothing under '
          'it is copied', () {
        sandbox.write(
            'envs/prod/main.tf', 'terraform {\n  backend "s3" {}\n}\n');
        final locked = p.join(sandbox.fixture, 'envs/prod');
        Process.runSync('chmod', ['000', locked]);
        addTearDown(() => Process.runSync('chmod', ['755', locked]));

        final result = runScript(['validate']);

        expect(result.exitCode, 0, reason: '${result.stderr}');
        final count = RegExp(r'^unreadable_skipped=(\d+)$', multiLine: true)
            .firstMatch(result.stdout as String)
            ?.group(1);
        expect(int.parse(count!), greaterThanOrEqualTo(1));
        final files = sandbox
            .calls()
            .firstWhere((c) => c.args.first == 'init')
            .copiedFiles;
        expect(files.where((f) => f.contains('envs/prod')), isEmpty);
      }, skip: chmodSkip);

      test(
          'a repository holding only a reports directory yields no roots and no skips',
          () {
        for (final path in [
          'main.tf',
          'modules',
          'envs',
          'terraform.tfstate',
          '.terraform',
          '.git',
        ]) {
          sandbox.remove(path);
        }
        sandbox
          ..write('reports/audit.md', 'earlier report\n')
          ..write('reports/old/main.tf', 'provider "aws" {}\n');

        final result = runScript(['roots']);

        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect(result.stdout, isEmpty);
        expect(result.stderr, 'symlinks_removed=0\nunreadable_skipped=0\n');
      }, skip: skipReason);

      for (final dir in [
        '.envs',
        '.ENVS',
        '.env-prod',
        '.env_local',
        '.envs.d',
        '.ENVS-prod',
        '.envs_local',
      ]) {
        test(
            'an unreadable directory named $dir is excluded before reading, '
            'so it is not counted as skipped', () {
          sandbox.write('$dir/x', 'secret\n');
          final locked = p.join(sandbox.fixture, dir);
          Process.runSync('chmod', ['000', locked]);
          addTearDown(() => Process.runSync('chmod', ['755', locked]));

          final result = runScript(['roots']);

          expect(result.exitCode, 0, reason: '${result.stderr}');
          expect(result.stderr, 'symlinks_removed=0\nunreadable_skipped=0\n');
        }, skip: chmodSkip);
      }

      test(
          'an unreadable directory named .env* is excluded before reading, so '
          'it is not counted as skipped', () {
        sandbox.write('.env.d/x', 'secret\n');
        final locked = p.join(sandbox.fixture, '.env.d');
        Process.runSync('chmod', ['000', locked]);
        addTearDown(() => Process.runSync('chmod', ['755', locked]));

        final result = runScript(['roots']);

        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect(result.stderr, 'symlinks_removed=0\nunreadable_skipped=0\n');
      }, skip: chmodSkip);

      for (final (name, lockedFile, dirMode, count) in [
        ('an unreadable directory with two files counts once', false, '000', 1),
        (
          'a readable but unsearchable directory with two files counts once',
          false,
          '644',
          1,
        ),
        (
          'an unreadable directory with two files and an unreadable file in '
              'a readable one count twice',
          true,
          '000',
          2,
        ),
      ]) {
        test(name, () {
          sandbox
            ..write('locked/a.tf', 'provider "aws" {}\n')
            ..write('locked/b.tf', 'provider "aws" {}\n')
            ..write('envs/dev/c.tf', 'provider "aws" {}\n');
          final modes = {
            p.join(sandbox.fixture, 'locked'): dirMode,
            if (lockedFile) p.join(sandbox.fixture, 'envs/dev/c.tf'): '000',
          };
          modes.forEach((path, mode) {
            Process.runSync('chmod', [mode, path]);
          });
          addTearDown(() {
            for (final path in modes.keys) {
              Process.runSync('chmod', ['755', path]);
            }
          });

          final result = runScript(['roots']);

          expect(result.exitCode, 0, reason: '${result.stderr}');
          expect(
            result.stderr,
            'symlinks_removed=0\nunreadable_skipped=$count\n',
          );
        }, skip: chmodSkip);
      }

      test(
          'the post-extraction cleanup removes the secret and cache '
          'directories and keeps plain-word names', () {
        final extracted = sandbox.extract(extractionCommand!);
        expect(extracted.exitCode, 0, reason: '${extracted.stderr}');
        final cleanup = File(p.join(sandbox.fixture, _scriptPath))
            .readAsLinesSync()
            .where(
              (l) =>
                  l.startsWith(r'  find "$tmp/src" -type d') &&
                  l.contains('rm -rf'),
            )
            .toList();
        expect(cleanup, hasLength(1));
        final work = p.join(sandbox.root, 'cleanup');
        for (final path in [
          '.envs.d/secret',
          '.ENVS-prod/secret',
          '.envs_local/secret',
          '.ENV/x',
          '.env.d/x',
          '.terraform/x',
          'modules/.terragrunt-cache/x',
          '.environments/a/main.tf',
          '.envsuffix/main.tf',
        ]) {
          File(p.join(work, 'src', path)).createSync(recursive: true);
        }

        final result = Process.runSync(
          '/bin/sh',
          ['-c', cleanup.single],
          environment: {'PATH': '/usr/bin:/bin', 'tmp': work},
          includeParentEnvironment: false,
        );

        expect(result.exitCode, 0, reason: '${result.stderr}');
        final left = Directory(p.join(work, 'src'))
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => p.relative(f.path, from: p.join(work, 'src')))
            .toSet();
        expect(left, {'.environments/a/main.tf', '.envsuffix/main.tf'});
      }, skip: skipReason);

      test(
          'a file or directory removed after the walk is left out and not '
          'counted as unreadable', () {
        sandbox
          ..write('gone.tf', 'provider "aws" {}\n')
          ..write('gonedir/x.tf', 'provider "aws" {}\n');
        final extracted = sandbox.extract(extractionCommand!);
        expect(extracted.exitCode, 0, reason: '${extracted.stderr}');
        // The removal runs between the walk and the readability checks, as a
        // concurrent writer would.
        final script = File(p.join(sandbox.fixture, _scriptPath));
        final original = script.readAsStringSync();
        final patched = original.replaceFirst(
          '\n  n_dirs=0\n',
          '\n  rm -rf ./gone.tf ./gonedir\n  n_dirs=0\n',
        );
        expect(patched, isNot(original), reason: 'anchor not found');
        script.writeAsStringSync(patched);

        final result = sandbox.run(['roots']);

        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect(result.stderr, 'symlinks_removed=0\nunreadable_skipped=0\n');
      }, skip: skipReason);

      test(
          'a TMPDIR inside the repository is refused before anything is '
          'created in it', () {
        // mktemp cannot create anything in a read-only directory, so only a
        // check made before mktemp reports the refusal.
        final inside = Directory(p.join(sandbox.fixture, 'scratch'))
          ..createSync();
        Process.runSync('chmod', ['555', inside.path]);
        addTearDown(() => Process.runSync('chmod', ['755', inside.path]));

        final result = runScript(['validate'], env: {'TMPDIR': inside.path});

        expect(result.exitCode, 2, reason: '${result.stderr}');
        expect(result.stderr, contains('TMPDIR is inside the repository'));
        expect(File(sandbox.log).readAsStringSync(), isEmpty);
      }, skip: chmodSkip);

      group('tar failures', () {
        // The runner is copied with a `tar` shell function in front of the
        // system tar that mimics what tar reports in each scenario.
        const fakeTar = r'''
tar() {
  case $FAKE_TAR:$1 in
    old_gnu:--version) echo 'tar (GNU tar) 1.28'; return 0 ;;
    old_gnu:--help) echo 'Usage: tar [OPTION...] [FILE]...'; return 0 ;;
  esac
  case $1 in -cf) ;; *) command tar "$@"; return ;; esac
  for last; do :; done
  case $FAKE_TAR in
    vanished)
      grep -v '^\./main\.tf$' "$last" >"$last.f"
      command tar -cf "$2" --no-recursion -T "$last.f"
      echo 'tar: ./main.tf: Cannot stat: No such file or directory' >&2
      echo 'tar: Exiting with failure status due to previous errors' >&2
      return 2 ;;
    short_archive)
      : | command tar -cf "$2" --no-recursion -T /dev/null
      echo 'tar: (null): Cannot stat: No such file or directory' >&2
      return 1 ;;
    null_unlisted)
      command tar -cf "$2" --no-recursion -T "$last"
      echo 'tar: (null): Cannot open: No such file or directory' >&2
      return 1 ;;
    unknown)
      command tar -cf "$2" --no-recursion -T "$last"
      echo 'tar: Unrecognized archive format' >&2
      return 1 ;;
  esac
}
''';

        ProcessResult runWithFakeTar(String mode) {
          final extracted = sandbox.extract(extractionCommand!);
          expect(extracted.exitCode, 0, reason: '${extracted.stderr}');
          final script = File(p.join(sandbox.fixture, _scriptPath));
          final original = script.readAsStringSync();
          final patched = original.replaceFirst(
            '\nexport PATH\n',
            '\nexport PATH\n$fakeTar',
          );
          expect(patched, isNot(original), reason: 'anchor not found');
          script.writeAsStringSync(patched);
          return sandbox.run(['validate'], env: {'FAKE_TAR': mode});
        }

        test('a listed file that vanished while archiving is tolerated', () {
          final result = runWithFakeTar('vanished');

          expect(result.exitCode, 0, reason: '${result.stderr}');
          final files = sandbox
              .calls()
              .firstWhere((c) => c.args.first == 'init')
              .copiedFiles;
          expect(files, isNot(contains('./main.tf')));
          expect(files, contains('./envs/dev/main.tf'));
        }, skip: skipReason);

        for (final (mode, why, message) in [
          (
            'short_archive',
            'an archive short of its listed files although tar reports only '
                'a vanished file',
            'the copy holds 0 entries',
          ),
          (
            'null_unlisted',
            'a (null) line that no tolerated pattern covers',
            'tar: (null): Cannot open',
          ),
          (
            'unknown',
            'an unrecognised stderr line',
            'tar: Unrecognized archive format',
          ),
          (
            'old_gnu',
            'a GNU tar without --verbatim-files-from',
            '1.29',
          ),
        ]) {
          test('$why is fatal', () {
            final result = runWithFakeTar(mode);

            expect(result.exitCode, 1);
            expect(result.stderr, contains(message));
            expect(
              sandbox.calls().where((c) => c.args.first == 'init'),
              isEmpty,
            );
          }, skip: skipReason);
        }
      });

      for (final subcommand in ['fmt', 'validate', 'tflint']) {
        test(
            '$subcommand never copies .tflint.d or terraform.d, so no '
            'committed plugin is reachable', () {
          sandbox
            ..write('.tflint.d/plugins/tflint-ruleset-x', 'binary\n')
            ..write('terraform.d/plugins/terraform-provider-x', 'binary\n')
            ..write('envs/dev/.tflint.d/plugins/y', 'binary\n');

          runScript([subcommand]);

          final inCopy =
              sandbox.calls().where((c) => c.copiedFiles.isNotEmpty).toList();
          expect(inCopy, isNotEmpty);
          expect(inCopy.map((c) => c.localDirs), everyElement('0'));
        }, skip: skipReason);
      }
    });

    group('tflint environment', () {
      test(
          'points TFLINT_PLUGIN_DIR into the temporary directory and turns '
          'mise auto-install off', () {
        runScript(['tflint']);

        final calls = sandbox.calls();
        expect(calls, isNotEmpty);
        for (final call in calls) {
          expect(call.envNames, contains('TFLINT_PLUGIN_DIR'));
          expect(call.pluginDir, startsWith(p.join(sandbox.tmp, 'tf-static.')));
          expect(call.miseAutoInstall, 'false');
        }
      }, skip: skipReason);
    });

    group('PATH handling', () {
      const utilities = [
        'tar', 'find', 'sed', 'awk', 'grep', 'sort', 'cat', 'mktemp', 'rm',
        'wc', 'tr', 'dirname', 'basename', 'readlink', 'paste', 'tail', //
      ];

      for (final subcommand in ['validate', 'tflint']) {
        test(
            '$subcommand never runs a tar, find or other utility planted on '
            'the caller\'s PATH or in the repository', () {
          final markers = Directory(p.join(sandbox.root, 'markers'))
            ..createSync();
          for (final dir in [
            p.join(sandbox.root, 'evil-bin'),
            p.join(sandbox.fixture, 'vendored-bin'),
            sandbox.fixture,
          ]) {
            for (final name in utilities) {
              File(p.join(dir, name))
                ..createSync(recursive: true)
                ..writeAsStringSync(
                  '#!/bin/sh\necho ran > "${markers.path}/$name"\nexit 99\n',
                );
              Process.runSync('chmod', ['+x', p.join(dir, name)]);
            }
          }

          final result = runScript(
            [subcommand],
            pathDirs: [
              p.join(sandbox.root, 'evil-bin'),
              p.join(sandbox.fixture, 'vendored-bin'),
              '.',
              sandbox.bin,
              '/usr/bin',
              '/bin',
            ],
          );

          expect(result.exitCode, 0, reason: '${result.stderr}');
          expect(
            markers.listSync().map((e) => p.basename(e.path)),
            isEmpty,
          );
          expect(sandbox.calls(), isNotEmpty);
          expect(
            _lines(result),
            contains('== root: . status: ${switch (subcommand) {
              'validate' => 'ok',
              _ => 'clean',
            }} reason: none'),
          );
        }, skip: skipReason);
      }

      test(
          'starts terraform and tflint with exactly the system directories as '
          'PATH, whatever the caller\'s PATH holds', () {
        final lintDir = p.join(sandbox.root, 'lint-bin');
        sandbox.installStub(lintDir, 'tflint');
        final linkedBin = p.join(sandbox.root, 'linked-bin');
        final linkedLint = p.join(sandbox.root, 'linked-lint');
        Link(linkedBin).createSync(sandbox.bin);
        Link(linkedLint).createSync(lintDir);

        runScript(
          ['tools'],
          pathDirs: [
            linkedLint,
            linkedBin,
            '/opt/leak/bin',
            '/usr/bin',
            '/bin',
          ],
        );

        final byBinary = {
          for (final call in sandbox.calls()) call.binary: call.path,
        };
        expect(byBinary, {
          'terraform': '/usr/bin:/bin:/usr/sbin:/sbin',
          'tflint': '/usr/bin:/bin:/usr/sbin:/sbin',
        });
      }, skip: skipReason);
    });

    group('root limit', () {
      for (final (subcommand, okStatus) in [
        ('validate', 'ok reason: none'),
        ('tflint', 'clean reason: none'),
      ]) {
        test('$subcommand handles ten roots and reports the eleventh as limit',
            () {
          for (final path in ['main.tf', 'modules', 'envs']) {
            sandbox.remove(path);
          }
          for (final n in [
            '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', //
          ]) {
            sandbox.write(
              'r$n/main.tf',
              'terraform {\n  backend "s3" {}\n}\n',
            );
          }

          final result = runScript([subcommand]);

          expect(
            _lines(result).where((l) => l.startsWith('== root:')),
            [
              for (final n in [
                '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', //
              ])
                '== root: r$n status: $okStatus',
              '== root: r11 status: not_run reason: limit',
            ],
          );
        }, skip: skipReason);
      }
    });
  });
}
