import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:somnio/src/runner/project_validator.dart';
import 'package:test/test.dart';

void main() {
  late ProjectValidator validator;
  late Directory tmpDir;

  setUp(() {
    validator = ProjectValidator();
    tmpDir = Directory.systemTemp.createTempSync('somnio_pv_');
    addTearDown(() => tmpDir.deleteSync(recursive: true));
  });

  void writeFile(String name, String content) {
    File(p.join(tmpDir.path, name)).writeAsStringSync(content);
  }

  // ---------------------------------------------------------------------------
  // validate() dispatch
  // ---------------------------------------------------------------------------
  group('validate dispatch', () {
    test('flutter dispatches to _validateFlutter (success)', () {
      writeFile('pubspec.yaml', 'name: app');
      expect(validator.validate('flutter', tmpDir.path), isNull);
    });

    test('flutter dispatches to _validateFlutter (failure)', () {
      final error = validator.validate('flutter', tmpDir.path);
      expect(error, isNotNull);
      expect(error, contains('pubspec.yaml'));
      expect(error, contains('Flutter project root'));
    });

    test('nestjs dispatches to _validateNestjs (success)', () {
      writeFile('package.json', '{"dependencies":{"@nestjs/core":"^10"}}');
      expect(validator.validate('nestjs', tmpDir.path), isNull);
    });

    test('security always returns null (framework-agnostic)', () {
      expect(validator.validate('security', tmpDir.path), isNull);
    });

    test('default dispatches to _validateGeneric', () {
      writeFile('go.mod', 'module example');
      expect(validator.validate('go', tmpDir.path), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // _validateNextjs branches
  // ---------------------------------------------------------------------------
  group('_validateNextjs', () {
    test('returns error when package.json missing', () {
      final error = validator.validate('nextjs', tmpDir.path);
      expect(error, isNotNull);
      expect(error, contains('Next.js project root'));
    });

    test('returns error when next is not a dependency', () {
      writeFile('package.json', '{"dependencies":{"next-auth":"^5"}}');
      final error = validator.validate('nextjs', tmpDir.path);
      expect(error, isNotNull);
      expect(error, contains('next dependency'));
    });

    test('accepts a project that depends on next', () {
      writeFile('package.json', '{"dependencies":{"next": "^16"}}');
      expect(validator.validate('nextjs', tmpDir.path), isNull);
    });

    test('the security audit prefix uses the same check', () {
      final error = validator.validate('nextjs_security', tmpDir.path);
      expect(error, isNotNull);
      writeFile('package.json', '{"dependencies":{"next":"^16"}}');
      expect(validator.validate('nextjs_security', tmpDir.path), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // _validateNestjs branches
  // ---------------------------------------------------------------------------
  group('_validateNestjs', () {
    test('returns error when package.json missing', () {
      final error = validator.validate('nestjs', tmpDir.path);
      expect(error, isNotNull);
      expect(error, contains('No package.json found'));
    });

    test('returns error when @nestjs/core dependency absent', () {
      writeFile('package.json', '{"dependencies":{"express":"^4"}}');
      final error = validator.validate('nestjs', tmpDir.path);
      expect(error, isNotNull);
      expect(error, contains('@nestjs/core'));
      expect(error, contains('does not appear to be a NestJS project'));
    });

    test('returns null when @nestjs/core present', () {
      writeFile('package.json', '{"dependencies":{"@nestjs/core":"^10"}}');
      expect(validator.validate('nestjs', tmpDir.path), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // _validateGeneric branches
  // ---------------------------------------------------------------------------
  group('_validateGeneric', () {
    test('known marker present → null', () {
      writeFile('Cargo.toml', '[package]');
      expect(validator.validate('rust', tmpDir.path), isNull);
    });

    test('known marker absent → error mentions marker and tech', () {
      final error = validator.validate('rust', tmpDir.path);
      expect(error, isNotNull);
      expect(error, contains('Cargo.toml'));
      expect(error, contains('rust project root'));
    });

    test('python marker (pyproject.toml) present → null', () {
      writeFile('pyproject.toml', '[tool.poetry]');
      expect(validator.validate('python', tmpDir.path), isNull);
    });

    test('package.json-based tech (react) present → null', () {
      writeFile('package.json', '{}');
      expect(validator.validate('react', tmpDir.path), isNull);
    });

    test('unknown technology → null (skips validation)', () {
      expect(validator.validate('somethingelse', tmpDir.path), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // _validateTerraform branches
  // ---------------------------------------------------------------------------
  group('_validateTerraform', () {
    void touch(String relative) {
      final file = File(p.join(tmpDir.path, relative));
      file.parent.createSync(recursive: true);
      file.writeAsStringSync('');
    }

    const cases = <String, ({String path, bool passes})>{
      'root .tf passes': (path: 'main.tf', passes: true),
      'nested .tf at depth 3 passes': (path: 'a/b/c/main.tf', passes: true),
      '.tofu-only repo passes': (path: 'main.tofu', passes: true),
      '.tf.json passes': (path: 'main.tf.json', passes: true),
      '.tofu.json passes': (path: 'main.tofu.json', passes: true),
      'file at the depth limit (5) passes': (
        path: 'a/b/c/d/e/main.tf',
        passes: true
      ),
      'file deeper than the limit fails': (
        path: 'a/b/c/d/e/f/main.tf',
        passes: false
      ),
      '.tf only under .terraform/ fails': (
        path: '.terraform/modules/m/main.tf',
        passes: false
      ),
      '.tf only under .terragrunt-cache/ fails': (
        path: '.terragrunt-cache/x/main.tf',
        passes: false
      ),
      '.tf only under node_modules/ fails': (
        path: 'node_modules/pkg/main.tf',
        passes: false
      ),
      '.tf only under vendor/ fails': (
        path: 'vendor/pkg/main.tf',
        passes: false
      ),
      '.tf only under .git/ fails': (path: '.git/x/main.tf', passes: false),
      '.tf under another hidden dir passes': (
        path: '.infra/main.tf',
        passes: true
      ),
      'non-Terraform file fails': (path: 'main.txt', passes: false),
    };

    for (final entry in cases.entries) {
      test(entry.key, () {
        touch(entry.value.path);
        final error = validator.validate('terraform', tmpDir.path);
        if (entry.value.passes) {
          expect(error, isNull);
        } else {
          expect(error, isNotNull);
        }
      });
    }

    test('empty directory fails with a message naming all four patterns', () {
      final error = validator.validate('terraform', tmpDir.path);
      expect(error, isNotNull);
      for (final pattern in ['*.tf', '*.tf.json', '*.tofu', '*.tofu.json']) {
        expect(error, contains(pattern));
      }
    });

    test(
        'a symlink is not followed: a linked tree with .tf and a loop do not '
        'count', () {
      final outside = Directory.systemTemp.createTempSync('somnio_pv_out_');
      addTearDown(() => outside.deleteSync(recursive: true));
      File(p.join(outside.path, 'main.tf')).writeAsStringSync('');
      Link(p.join(tmpDir.path, 'linked')).createSync(outside.path);
      Link(p.join(tmpDir.path, 'loop')).createSync(tmpDir.path);
      expect(validator.validate('terraform', tmpDir.path), isNotNull);
    },
        skip:
            Platform.isWindows ? 'symlinks need privileges on Windows' : false);
  });
}
