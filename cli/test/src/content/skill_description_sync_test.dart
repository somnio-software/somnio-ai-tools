import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:somnio/src/content/content_loader.dart';
import 'package:somnio/src/content/skill_registry.dart';
import 'package:test/test.dart';

/// CONTRIBUTING.md: a description stays under this many characters, because
/// agents list every installed skill's description in a shared budget.
const _descriptionLimit = 200;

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

/// Repo-relative paths of the workflow files of the skill in [skillDir].
List<String> _workflowPaths(String root, String skillDir) {
  final dir = Directory(p.join(root, skillDir, '.agent', 'workflows'));
  if (!dir.existsSync()) return const [];
  return dir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.md'))
      .map((f) => p.relative(f.path, from: root))
      .toList()
    ..sort();
}

void main() {
  final root = _repoRoot();
  final loader = ContentLoader(root);
  final registered = [
    for (final s in SkillRegistry.skills)
      (s.name, s.planRelativePath, s.description),
    for (final s in SkillRegistry.workflowSkills)
      (s.name, s.planRelativePath, s.description),
  ];
  // Includes skills with no registry entry, such as weekly-audit-checks.
  final skillFiles = Directory(p.join(root, 'skills'))
      .listSync()
      .whereType<Directory>()
      .map((d) => p.join('skills', p.basename(d.path), 'SKILL.md'))
      .where((path) => File(p.join(root, path)).existsSync())
      .toList()
    ..sort();

  group('skill descriptions', () {
    group('do not drift from the registry', () {
      for (final (name, planPath, description) in registered) {
        test('in the SKILL.md and workflow frontmatter of $name', () {
          final paths = [
            planPath,
            ..._workflowPaths(root, p.dirname(planPath)),
          ];

          // A literal (`|`) YAML block keeps its line breaks, which are only
          // wrapping here.
          final authored = {
            for (final path in paths)
              path: loader
                  .loadPlanFrontmatter(path)['description']
                  ?.replaceAll('\n', ' '),
          };

          expect(authored, {
            for (final path in paths) path: description.trim(),
          });
        });
      }
    });

    group('stay under the shared listing budget', () {
      for (final path in skillFiles) {
        test('in $path', () {
          final description = loader.loadPlanFrontmatter(path)['description'];

          expect(description, hasLength(lessThan(_descriptionLimit)));
        });
      }
    });
  });
}
