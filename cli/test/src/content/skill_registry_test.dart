import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:somnio/src/content/skill_registry.dart';
import 'package:test/test.dart';

/// Walks up from the test's working directory until it finds the repo root
/// (the directory that contains the top-level `skills/` folder).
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

void main() {
  group('SkillRegistry.findWorkflowById', () {
    test('resolves a workflow skill by id', () {
      final skill = SkillRegistry.findWorkflowById('git_commit_format');
      expect(skill, isNotNull);
      expect(skill!.name, 'git-commit-format');
    });

    test('resolves a workflow skill by name', () {
      final skill = SkillRegistry.findWorkflowById('git-commit-format');
      expect(skill, isNotNull);
      expect(skill!.id, 'git_commit_format');
    });

    test('resolves optimize-claude-config by id and name', () {
      final byId = SkillRegistry.findWorkflowById('optimize_claude_config');
      final byName = SkillRegistry.findWorkflowById('optimize-claude-config');
      expect(byId, isNotNull);
      expect(byId!.name, 'optimize-claude-config');
      expect(byId.displayName, 'Optimize Claude Config');
      expect(byName?.id, 'optimize_claude_config');
    });

    test('resolves git-pr-format by id and name', () {
      final byId = SkillRegistry.findWorkflowById('git_pr_format');
      final byName = SkillRegistry.findWorkflowById('git-pr-format');
      expect(byId, isNotNull);
      expect(byId!.name, 'git-pr-format');
      expect(byId.displayName, 'Git PR Format');
      expect(byName?.id, 'git_pr_format');
    });

    test('returns null for an unknown id', () {
      expect(SkillRegistry.findWorkflowById('does-not-exist'), isNull);
    });

    test('does not resolve audit bundle ids as workflow skills', () {
      // flutter_health is an audit bundle, not a workflow skill.
      expect(SkillRegistry.findWorkflowById('flutter_health'), isNull);
      expect(SkillRegistry.findById('flutter_health'), isNotNull);
    });
  });

  group('registered skill files exist on disk', () {
    final root = _repoRoot();

    test('every workflow skill has its SKILL.md present', () {
      for (final skill in SkillRegistry.workflowSkills) {
        final file = File(p.join(root, skill.planRelativePath));
        expect(
          file.existsSync(),
          isTrue,
          reason: '${skill.name}: missing ${skill.planRelativePath}',
        );
      }
    });

    test('weekly-audit-fixer ships its gate script', () {
      final fixer = SkillRegistry.findWorkflowById('weekly-audit-fixer')!;
      expect(fixer.assetDirectories, ['skills/weekly-audit-fixer/scripts']);
      final script =
          p.join(root, fixer.assetDirectories.single, 'fixer_gates.py');
      expect(File(script).existsSync(), isTrue, reason: 'missing $script');
    });

    test('every audit bundle has its SKILL.md present', () {
      for (final bundle in SkillRegistry.skills) {
        final file = File(p.join(root, bundle.planRelativePath));
        expect(
          file.existsSync(),
          isTrue,
          reason: '${bundle.name}: missing ${bundle.planRelativePath}',
        );
      }
    });
  });

  group('SkillRegistry.findById', () {
    test('resolves a bundle by its id', () {
      final skill = SkillRegistry.findById('nestjs_plan');
      expect(skill, isNotNull);
      expect(skill!.name, 'nestjs-best-practices');
    });

    test('returns null for an unknown id', () {
      expect(SkillRegistry.findById('nope'), isNull);
    });
  });

  group('SkillRegistry.findByName', () {
    test('resolves a bundle by its name', () {
      final skill = SkillRegistry.findByName('flutter-health-audit');
      expect(skill, isNotNull);
      expect(skill!.id, 'flutter_health');
    });

    test('resolves a bundle by an alias', () {
      final byLong = SkillRegistry.findByName('somnio-fh');
      final byShort = SkillRegistry.findByName('fh');
      expect(byLong?.id, 'flutter_health');
      expect(byShort?.id, 'flutter_health');
    });

    test('resolves python_health by somnio-ph and ph aliases', () {
      final byLong = SkillRegistry.findByName('somnio-ph');
      final byShort = SkillRegistry.findByName('ph');
      expect(byLong?.id, 'python_health');
      expect(byShort?.id, 'python_health');
    });

    test('resolves python_plan by somnio-pp and pp aliases', () {
      final byLong = SkillRegistry.findByName('somnio-pp');
      final byShort = SkillRegistry.findByName('pp');
      expect(byLong?.id, 'python_plan');
      expect(byShort?.id, 'python_plan');
    });

    test('resolves Terraform aliases to the matching bundle', () {
      const expected = {
        'somnio-th': 'terraform_health',
        'th': 'terraform_health',
        'somnio-tp': 'terraform_plan',
        'tp': 'terraform_plan',
      };
      for (final entry in expected.entries) {
        expect(SkillRegistry.findByName(entry.key)?.id, entry.value,
            reason: 'alias ${entry.key}');
      }
    });

    test('returns null for an unknown name or alias', () {
      expect(SkillRegistry.findByName('unknown-skill'), isNull);
    });
  });

  group('SkillRegistry.technologies', () {
    test('returns unique, sorted technology display names', () {
      final techs = SkillRegistry.technologies;
      expect(
        techs,
        containsAll(
          [
            '.NET',
            'Flutter',
            'NestJS',
            'Next.js',
            'Python',
            'React',
            'Security'
          ],
        ),
      );
      // Sorted and de-duplicated.
      final sorted = [...techs]..sort();
      expect(techs, sorted);
    });
  });

  group('SkillRegistry.byTechnologies', () {
    test('returns the three Next.js bundles', () {
      final bundles = SkillRegistry.byTechnologies(['Next.js']);
      expect(
        bundles.map((b) => b.id),
        unorderedEquals(
          ['nextjs_health', 'nextjs_plan', 'nextjs_security_audit'],
        ),
      );
      expect(
        bundles.map((b) => b.techPrefix).toSet(),
        {'nextjs', 'nextjs_security'},
      );
    });

    test('returns bundles matching the given technologies', () {
      final bundles = SkillRegistry.byTechnologies(['Flutter']);
      expect(bundles, isNotEmpty);
      expect(bundles.every((b) => b.techDisplayName == 'Flutter'), isTrue);
      // Two Flutter bundles: health + best-practices.
      expect(bundles.map((b) => b.id),
          containsAll(['flutter_health', 'flutter_plan']));
    });

    test('returns bundles matching Python technology', () {
      final bundles = SkillRegistry.byTechnologies(['Python']);
      expect(bundles, isNotEmpty);
      expect(bundles.map((b) => b.id),
          containsAll(['python_health', 'python_plan']));
      expect(bundles.every((b) => b.techDisplayName == 'Python'), isTrue);
    });

    test('returns both Terraform bundles under the terraform prefix', () {
      final bundles = SkillRegistry.byTechnologies(['Terraform']);
      expect(bundles.map((b) => b.id),
          unorderedEquals(['terraform_health', 'terraform_plan']));
      expect(bundles.map((b) => b.techPrefix).toSet(), {'terraform'});
    });

    test('returns empty when no technology matches', () {
      expect(SkillRegistry.byTechnologies(['Rust']), isEmpty);
    });
  });
}
